import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'mpesa_service.dart';
import 'mpesa_models.dart';
import '../invoices/invoice_controller.dart';
import '../invoices/invoice_service.dart';

final mpesaServiceProvider = Provider((ref) => MpesaService());

enum MpesaStatus { idle, loading, waitingPin, verifying, success, failed }

class MpesaState {
  final MpesaStatus status;
  final String? message;
  final String? checkoutRequestId;

  const MpesaState({
    this.status = MpesaStatus.idle,
    this.message,
    this.checkoutRequestId,
  });

  MpesaState copyWith({
    MpesaStatus? status,
    String? message,
    String? checkoutRequestId,
  }) =>
      MpesaState(
        status: status ?? this.status,
        message: message ?? this.message,
        checkoutRequestId: checkoutRequestId ?? this.checkoutRequestId,
      );
}

class MpesaNotifier extends StateNotifier<MpesaState> {
  final MpesaService _mpesa;
  final InvoiceService _invoiceService;
  Timer? _pollingTimer;

  MpesaNotifier(this._mpesa, this._invoiceService)
      : super(const MpesaState());

  Future<void> payInvoice({
    required String invoiceId,
    required double amount,
    required String phone,
    required String invoiceNumber,
  }) async {
    state = state.copyWith(
        status: MpesaStatus.loading, message: 'Inatuma ombi...');

    try {
      final response = await _mpesa.stkPush(
        phoneNumber: phone,
        amount: amount,
        accountReference: invoiceNumber,
        description: 'Malipo ya $invoiceNumber',
      );

      await _saveTransaction(
        invoiceId: invoiceId,
        response: response,
        phone: phone,
        amount: amount,
      );

      state = state.copyWith(
        status: MpesaStatus.waitingPin,
        message:
            'Ombi limetumwa! Ingiza PIN yako ya M-Pesa kwenye simu yako.',
        checkoutRequestId: response.checkoutRequestId,
      );

      _startPolling(
        checkoutRequestId: response.checkoutRequestId,
        invoiceId: invoiceId,
      );
    } on MpesaException catch (e) {
      state =
          state.copyWith(status: MpesaStatus.failed, message: e.message);
    } catch (e) {
      state = state.copyWith(
          status: MpesaStatus.failed,
          message: 'Hitilafu isiyotarajiwa: $e');
    }
  }

  void _startPolling(
      {required String checkoutRequestId, required String invoiceId}) {
    int attempts = 0;
    const maxAttempts = 10;

    _pollingTimer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      attempts++;

      if (attempts >= maxAttempts) {
        timer.cancel();
        state = state.copyWith(
            status: MpesaStatus.failed,
            message: 'Muda umekwisha. Angalia simu yako.');
        return;
      }

      state = state.copyWith(
          status: MpesaStatus.verifying,
          message: 'Inathibitisha malipo... ($attempts/$maxAttempts)');

      try {
        final query = await _mpesa.queryStkStatus(checkoutRequestId);

        if (query.isSuccess) {
          timer.cancel();
          await _invoiceService.updateStatus(
              kBusinessId, invoiceId, 'paid',
              paymentMethod: 'mpesa');
          await _updateTransactionStatus(
              checkoutRequestId: checkoutRequestId, status: 'success');
          state = state.copyWith(
              status: MpesaStatus.success,
              message: 'Malipo yamefanikiwa! 🎉');
        } else if (!query.isPending) {
          timer.cancel();
          await _updateTransactionStatus(
              checkoutRequestId: checkoutRequestId, status: 'failed');
          state = state.copyWith(
              status: MpesaStatus.failed, message: query.resultDesc);
        }
      } catch (_) {}
    });
  }

  Future<void> _saveTransaction({
    required String invoiceId,
    required StkPushResponse response,
    required String phone,
    required double amount,
  }) async {
    await FirebaseFirestore.instance
        .collection('businesses')
        .doc(kBusinessId)
        .collection('mpesa_transactions')
        .add({
      'invoiceId': invoiceId,
      'checkoutRequestId': response.checkoutRequestId,
      'merchantRequestId': response.merchantRequestId,
      'phone': phone,
      'amount': amount,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _updateTransactionStatus({
    required String checkoutRequestId,
    required String status,
  }) async {
    final snap = await FirebaseFirestore.instance
        .collection('businesses')
        .doc(kBusinessId)
        .collection('mpesa_transactions')
        .where('checkoutRequestId', isEqualTo: checkoutRequestId)
        .limit(1)
        .get();

    if (snap.docs.isNotEmpty) {
      await snap.docs.first.reference.update({
        'status': status,
        'completedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  void reset() {
    _pollingTimer?.cancel();
    state = const MpesaState();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }
}

final mpesaProvider =
    StateNotifierProvider<MpesaNotifier, MpesaState>((ref) {
  return MpesaNotifier(
    ref.read(mpesaServiceProvider),
    ref.read(invoiceServiceProvider),
  );
});
