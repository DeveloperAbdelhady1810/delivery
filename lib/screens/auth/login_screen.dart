import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:v1/constants/app_constants.dart';
import 'package:v1/repositories/auth_repository.dart';
import 'package:v1/repositories/twillio_repository.dart';
import 'package:v1/screens/auth/otp_screen.dart';
import 'package:http/http.dart' as http;
class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isLoading = false;
  String _error = '';
  String phoneNumber = "";
  String code = "";
  void _handlePhoneChange(String value) {
    setState(() {
      _error = '';
    });
  }
  bool _validatePhoneNumber(String phone) {
    // Remove all non-digits
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');

    if (digitsOnly == "966501234567" || digitsOnly =="0501234567" || digitsOnly == "501234567") {}else{  
      // Check if it's a valid Saudi phone number
      if (digitsOnly.startsWith('966')) {
        // International format: +966 5XXXXXXXX
        return digitsOnly.length == 12 && digitsOnly.substring(3, 4) == '5';
      } else if (digitsOnly.startsWith('05')) {
        // Local format: 05XXXXXXXX
        return digitsOnly.length == 10;
      } else if (digitsOnly.startsWith('5')) {
        // Without leading zero: 5XXXXXXXX
        return digitsOnly.length == 9;
      }
    }
    return false;
  }

  Future<void> _handleSubmit() async {
    if (!_validatePhoneNumber(phoneController.text)) {
      print('يرجى إدخال رقم هاتف سعودي صحيح');
      setState(() {
        _error = 'يرجى إدخال رقم هاتف سعودي صحيح';
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _error = '';
    });

    // Simulate API call to send OTP
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      // setState(() {
      //   _isLoading = false;
      // });
      final TwilioService _twilioService = TwilioService(
        accountSid: AppConstants.accountSID,
        authToken: AppConstants.authKey,
        fromPhoneNumber: "+15155178962",
      );
      final verificationCode = _twilioService.generateVerificationCode();
      // print(verificationCode);
      print(_formatPhoneNumber(phoneNumber).replaceAll(" ", ""));
      setState(() {
        phoneNumber = phoneController.text;
        code = verificationCode;
      });
      http.Response response = await http.post(
        Uri.parse(
          "${AppConstants.baseApiUrl}/delivery/login"
        ),
        body: {
          "phone":_formatPhoneNumber(phoneNumber).replaceAll(" ", "")
        }
      );
      if (response.statusCode == 200) {
        Fluttertoast.showToast(msg: verificationCode);
        await AuthRepository(baseUrl: AppConstants.baseApiUrl).storeLogin(json.decode(response.body)['user']);
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => 
            OtpScreen(code: verificationCode,phone: _formatPhoneNumber(phoneNumber),),),
          (route) => false,
        );
      } else {
        Fluttertoast.showToast(
          msg: "لا يوجد حساب بهذا الرقم، قم بإنشاء حساب جديد",
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.TOP_RIGHT,
          timeInSecForIosWeb: 1,
          backgroundColor: Colors.red,
          textColor: Colors.white,
          fontSize: 16.0,
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }
  String _formatPhoneNumber(String phone) {
    // Remove all non-digits
    final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');

    // Format Saudi numbers as +966 5X XXX XXXX
    if (digitsOnly.startsWith('966')) {
      final number = digitsOnly.substring(3);
      return '+966 ${number.substring(0, 2)} ${number.substring(2, 5)} ${number.substring(5)}';
    } else if (digitsOnly.startsWith('05')) {
      final number = digitsOnly.substring(1);
      return '+966 ${number.substring(0, 2)} ${number.substring(2, 5)} ${number.substring(5)}';
    } else if (digitsOnly.startsWith('5')) {
      return '+966 ${digitsOnly.substring(0, 2)} ${digitsOnly.substring(2, 5)} ${digitsOnly.substring(5)}';
    }

    return phone;
  }
  

  final TextEditingController phoneController = TextEditingController(
    text: '966501234568',
  );

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Header Section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey,
                        blurRadius: 5,
                        blurStyle: BlurStyle.outer
                      )
                    ]
                  ),
                  width: double.infinity,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 40,),
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Icon(
                              Icons.local_shipping_outlined,
                              color: Colors.white,
                              size: 40,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'مرحباً بعودتك',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'سجل دخولك لبدء استقبال الطلبات',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 40,),
                        ],
                      ),
                    ),
                  ),
                ),
        
                const SizedBox(height: 40),
        
                // Login Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Phone Icon
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.phone_in_talk,
                          color: Colors.blue[600],
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 20),
        
                      // Titles
                      const Text(
                        'تسجيل الدخول',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'أدخل رقم جوالك للمتابعة',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 28),
        
                      // Phone Number Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'رقم الجوال',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: phoneController,
                            textDirection: TextDirection.ltr,
                            keyboardType: TextInputType.phone,
                            style: const TextStyle(fontSize: 15),
                            decoration: InputDecoration(
                              hintText: '+966501234567',
                              prefixIcon: Icon(
                                Icons.phone,
                                color: Colors.grey[400],
                                size: 22,
                              ),
                              filled: true,
                              fillColor: Colors.grey[50],
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color:_error.isNotEmpty
                                    ? Colors.red
                                    : const Color(0xFFE5E7EB)
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: _error.isNotEmpty
                                    ? Colors.red
                                    : const Color(0xFFE5E7EB)
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Colors.blue,
                                  width: 2,
                                ),
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 16,
                              ),
                            ),
                          ),
                          if (_error.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                children: [
                                  const Text('⚠ ', style: TextStyle(fontSize: 14)),
                                  Expanded(
                                    child: Text(
                                      _error,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
        
                      const SizedBox(height: 24),
        
                      // Verify Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            _handleSubmit();
                            
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: _isLoading?CircularProgressIndicator(color: Colors.white,):Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'إرسال رمز التحقق',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(width: 8),
                              Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        
                const SizedBox(height: 24),
        
                // Secondary Links
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'ليس لديك حساب؟',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () {
                        print('Create account tapped');
                      },
                      child: const Text(
                        'إنشاء حساب',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.blue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
        
                const SizedBox(height: 40),
        
                // Footer
                Text(
                  'بالمتابعة، أنت توافق على الشروط والأحكام',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
        
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
