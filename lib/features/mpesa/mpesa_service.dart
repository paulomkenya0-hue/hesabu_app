import 'dart:convert';
import 'package:http/http.dart' as http;
import 'mpesa_config.dart';
import 'mpesa_models.dart';

class MpesaService {
  String? _accessToken;
  DateTime? _tokenExpiry;

  Future<String> _getAccessToken() async {
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken!;
    }

    final credentials = base64Encode(
      utf8.encode(
          '${MpesaConfig.consumerKey}:${MpesaConfig.consumerSecret}'),
    );

    final response = await http.get(
      Uri.parse(MpesaConfig.authUrl),
      headers: {'Authorization': 'Basic $credentials'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      _accessToken = data['access_token'];
      _tokenExpiry = DateTime.now().add(
        Duration(
            seconds:
                int.parse(data['expires_in'].toString()) - 60),
      );
      return _accessToken!;
    }

    throw MpesaException(
      code: 'AUTH_FAILED',
      message: 'Imeshindwa kupata access token: ${response.body}',
    );
  }

  Future<StkPushResponse> stkPush({
    required String phoneNumber,
    required double amount,
    required String accountReference,
    required String description,
  }) async {
    final token = await _getAccessToken();
    final timestamp = _timestamp();
    final password = _generatePassword(timestamp);
    final phone = _formatPhone(phoneNumber);

    final body = {
      'BusinessShortCode': MpesaConfig.businessShortCode,
      'Password': password,
      'Timestamp': timestamp,
      'TransactionType': MpesaConfig.transactionType,
      'Amount': amount.toInt().toString(),
      'PartyA': phone,
      'PartyB': MpesaConfig.businessShortCode,
      'PhoneNumber': phone,
      'CallBackURL': MpesaConfig.callbackUrl,
      'AccountReference': accountReference,
      'TransactionDesc': description,
    };

    final response = await http.post(
      Uri.parse(MpesaConfig.stkPushUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200 && data['ResponseCode'] == '0') {
      return StkPushResponse(
        merchantRequestId: data['MerchantRequestID'],
        checkoutRequestId: data['CheckoutRequestID'],
        responseCode: data['ResponseCode'],
        responseDescription: data['ResponseDescription'],
        customerMessage: data['CustomerMessage'],
      );
    }

    throw MpesaException(
      code: data['errorCode'] ?? 'STK_FAILED',
      message: data['errorMessage'] ?? 'STK Push imeshindwa',
    );
  }

  Future<StkQueryResponse> queryStkStatus(
      String checkoutRequestId) async {
    final token = await _getAccessToken();
    final timestamp = _timestamp();
    final password = _generatePassword(timestamp);

    final body = {
      'BusinessShortCode': MpesaConfig.businessShortCode,
      'Password': password,
      'Timestamp': timestamp,
      'CheckoutRequestID': checkoutRequestId,
    };

    final response = await http.post(
      Uri.parse(MpesaConfig.queryUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body),
    );

    final data = jsonDecode(response.body);

    return StkQueryResponse(
      resultCode: data['ResultCode']?.toString() ?? '-1',
      resultDesc: data['ResultDesc'] ?? 'Haijulikani',
      merchantRequestId: data['MerchantRequestID'] ?? '',
      checkoutRequestId: data['CheckoutRequestID'] ?? '',
    );
  }

  String _timestamp() {
    final now = DateTime.now();
    return '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }

  String _generatePassword(String timestamp) {
    final str =
        '${MpesaConfig.businessShortCode}${MpesaConfig.passkey}$timestamp';
    return base64Encode(utf8.encode(str));
  }

  String _formatPhone(String phone) {
    phone = phone.replaceAll(' ', '').replaceAll('-', '');
    if (phone.startsWith('+')) phone = phone.substring(1);
    if (phone.startsWith('0')) phone = '255${phone.substring(1)}';
    return phone;
  }
}
