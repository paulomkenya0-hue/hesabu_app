class StkPushResponse {
  final String merchantRequestId;
  final String checkoutRequestId;
  final String responseCode;
  final String responseDescription;
  final String customerMessage;

  const StkPushResponse({
    required this.merchantRequestId,
    required this.checkoutRequestId,
    required this.responseCode,
    required this.responseDescription,
    required this.customerMessage,
  });
}

class StkQueryResponse {
  final String resultCode;
  final String resultDesc;
  final String merchantRequestId;
  final String checkoutRequestId;

  const StkQueryResponse({
    required this.resultCode,
    required this.resultDesc,
    required this.merchantRequestId,
    required this.checkoutRequestId,
  });

  bool get isSuccess => resultCode == '0';
  bool get isPending => resultCode == '1032';
}

class MpesaException implements Exception {
  final String code;
  final String message;
  const MpesaException({required this.code, required this.message});

  @override
  String toString() => 'MpesaException($code): $message';
}
