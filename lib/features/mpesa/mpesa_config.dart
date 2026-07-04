class MpesaConfig {
  // ⚠️  Weka credentials hizi kwenye .env au Firebase Remote Config
  // Usiwahi commit production keys kwenye GitHub!
  static const consumerKey = 'YOUR_CONSUMER_KEY';
  static const consumerSecret = 'YOUR_CONSUMER_SECRET';
  static const businessShortCode = '174379'; // Sandbox shortcode
  static const passkey = 'YOUR_LIPA_NA_MPESA_PASSKEY';
  static const callbackUrl = 'https://your-domain.com/mpesa/callback';

  // Sandbox
  static const baseUrl = 'https://sandbox.safaricom.co.ke';

  // Production — uncomment ukiwa tayari kupeleka live
  // static const baseUrl = 'https://api.safaricom.co.ke';

  static const authUrl =
      '$baseUrl/oauth/v1/generate?grant_type=client_credentials';
  static const stkPushUrl =
      '$baseUrl/mpesa/stkpush/v1/processrequest';
  static const queryUrl =
      '$baseUrl/mpesa/stkpushquery/v1/query';
  static const transactionType = 'CustomerPayBillOnline';
}
