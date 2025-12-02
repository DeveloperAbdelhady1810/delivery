import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:v1/screens/home/home_screen.dart';
class OtpScreen extends StatefulWidget {
  OtpScreen({super.key, required this.code, required this.phone});
  final String code;
  final String phone;
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  
  String get _maskedPhoneNumber {
    // Mask as: +966 5X XXX XXXX
    final parts = widget.phone.split(' ');
    if (parts.length >= 4) {
      return '${parts[0]}${parts[1]}XXX${parts[3]}'.replaceAll("+", "");
    }
    return widget.phone;
  }
  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(
    4,
    (index) => FocusNode(),
  );

  bool _isLoading = false;
  bool _isResending = false;
  String _error = '';
  int _countdown = 60;
  bool _canResend = false;
  String get _otp {
    return _otpControllers.map((c) => c.text).join();
  }
  Future<void> _verifyOTP(String otpCode) async {
    setState(() {
      _isLoading = true;
      _error = '';
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    // Simple validation for demo (accept any 4-digit code)
    if (otpCode.length == 4 && otpCode==widget.code) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => 
          const HomeScreen(),),
        (route) => false,
      );
    } else {
      setState(() {
        _error = 'رمز التحقق غير صحيح، يرجى المحاولة مرة أخرى';
        _isLoading = false;
        // Clear OTP fields
        for (var controller in _otpControllers) {
          controller.clear();
        }
        _otpFocusNodes[0].requestFocus();
      });
    }
  }
  void _handleOTPChange(int index, String value) {
    print(index);
    setState(() {
      _error = '';
    });

    setState(() {
      if (value.isNotEmpty && index < 3) {
        // Move to next field
        _otpFocusNodes[index + 1].requestFocus();
      }
    });

    // Auto-submit when complete
    if (_otp.length == 4) {
      _verifyOTP(_otp);
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 60),
            // Top icon
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0D6EFD),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.local_shipping,
                  color: Colors.white, size: 40),
            ),
    
            const SizedBox(height: 16),
    
            // Title
            const Text(
              "مرحباً بعودتك",
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
    
            const SizedBox(height: 6),
    
            const Text(
              "سجل دخولك لبدء استقبال الطلبات",
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
    
            const SizedBox(height: 30),
    
            // Card
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12.withOpacity(0.05),
                    blurRadius: 10,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: Column(
                children: [
                  // Green circle icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6F7EA),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.check,
                        size: 34, color: Colors.green),
                  ),
    
                  const SizedBox(height: 16),
    
                  const Text(
                    "رمز التحقق",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
    
                  const SizedBox(height: 6),
    
                  const Text(
                    "أدخل الرمز المرسل إلى",
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
    
                  const SizedBox(height: 4),
    
                  Text(
                    _maskedPhoneNumber,
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                  ),
    
                  const SizedBox(height: 8),
    
                  const Text(
                    "تعديل رقم الجوال",
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                        decoration: TextDecoration.underline),
                  ),
    
                  const SizedBox(height: 20),
    
                  // OTP Fields
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.center,
                  //   children: List.generate(4, (index) {
                  //     return Container(
                  //       width: 45,
                  //       height: 55,
                  //       margin: const EdgeInsets.symmetric(horizontal: 4),
                  //       decoration: BoxDecoration(
                  //         borderRadius: BorderRadius.circular(8),
                  //         border: Border.all(color: Colors.black26),
                  //       ),
                  //     );
                  //   }),
                  // ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      4,
                      (index) => Container(
                        width: 56,
                        height: 56,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: TextField(
                            controller: _otpControllers[index],
                            focusNode: _otpFocusNodes[index],
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            maxLength: 1,
                            enabled: !_isLoading,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              counterText: '',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFFE5E7EB),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF059669),
                                  width: 2,
                                ),
                              ),
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            onChanged: (value) => _handleOTPChange(index, value),
                            onTap: () {
                              // Clear field on tap
                              _otpControllers[index].clear();
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
    
                  const SizedBox(height: 16),
    
                  // Error Message
                  if (_error.isNotEmpty)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('⚠️ ', style: TextStyle(fontSize: 14)),
                        Flexible(
                          child: Text(
                            _error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
    
                  // Loading Message
                  if (_isLoading)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF059669),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                           'جاري التحقق من الرمز...',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF059669),
                          ),
                        ),
                      ],
                    ),
    
                  const SizedBox(height: 24),
    
                  // // Confirm Button
                  // Container(
                  //   margin: const EdgeInsets.symmetric(horizontal: 20),
                  //   width: double.infinity,
                  //   child: ElevatedButton(
                  //     style: ElevatedButton.styleFrom(
                  //       backgroundColor: const Color(0xFF4CAF50),
                  //       padding: const EdgeInsets.symmetric(vertical: 14),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(14),
                  //       ),
                  //     ),
                  //     onPressed: () {
                  //       // if(code == controller)
                  //       if(otpCode.length == 4 && RegExp(r'^\d{4}$').hasMatch(_otpControllers.map) && otpCode==widget.code){
    
                  //       }
                  //     },
                  //     child: const Text(
                  //       "تأكيد وتسجيل الدخول",
                  //       style: TextStyle(fontSize: 16),
                  //     ),
                  //   ),
                  // ),
    
                  const SizedBox(height: 20),
    
                  const Text(
                    "لم تستلم الرمز؟",
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
    
                  const SizedBox(height: 4),
    
                  const Text(
                    "إعادة إرسال الرمز",
                    style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                        decoration: TextDecoration.underline),
                  ),
                ],
              ),
            ),
    
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}