import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:v1/constants/app_constants.dart';

class TwilioService {
  final String accountSid;
  final String authToken;
  final String fromPhoneNumber;

  TwilioService({
    required this.accountSid,
    required this.authToken,
    required this.fromPhoneNumber,
  });

  // إنشاء رمز تحقق عشوائي مكون من 6 أرقام
  String generateVerificationCode() {
    final random = Random();
    return (1000 + random.nextInt(9000)).toString();
  }

  // إرسال رمز التحقق عبر SMS
  Future<bool> sendVerificationCode(String toPhoneNumber, String code) async {
    try {
      final url = Uri.parse(AppConstants.twilioMessagesUrl);
      
      final body = {
        'From': fromPhoneNumber,
        'To': toPhoneNumber,
        'Body': 'Your verification code is: $code',
      };

      final credentials = '$accountSid:$authToken';
      final encodedCredentials = base64Encode(utf8.encode(credentials));

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Basic $encodedCredentials',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );

      if (response.statusCode == 201) {
        print('Verification code sent successfully');
        return true;
      } else {
        print('Failed to send verification code: ${response.body}');
        return false;
      }
    } catch (e) {
      print('Error sending verification code: $e');
      return false;
    }
  }

  // التحقق من صحة الرمز
  Future<bool> verifyCode(String sentCode, String enteredCode) async {
    return sentCode == enteredCode;
  }
}