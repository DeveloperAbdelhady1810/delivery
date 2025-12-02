import 'dart:math';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;
class AppConstants {
  // App Information
  static const String appName = 'Sahlat';
  static const String appNameArabic = 'سهلات';
  static const String appVersion = '1.0.0';
  
  // Twillio
  static const String verfiyServiceSID = "VA819037cc6943f7baf3fc12c05ad65db2";
  static const String friendlyName = "Sahalat-auth-v1";
  static const String accountSID = "AC879dda094a3b5b4583cc8f79752474bf";
  static const String authKey = "e3ca9a6da123e2f2fb37d84bd036b051";
  static const String twilioBaseUrl = 'https://api.twilio.com/2010-04-01/Accounts';
  static const String twilioMessagesUrl = '$twilioBaseUrl/$accountSID/Messages.json';

  // Boxes
  Box settings = Hive.box('settings');
  Box stores = Hive.box('stores');
  Box clinics = Hive.box('clinics');
  Box doctors = Hive.box('doctors');
  Box favorites = Hive.box('favorites');

  // Supabase Configuration
  static const String supabaseUrl = 'YOUR_SUPABASE_URL_HERE';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY_HERE';
  
  // API Endpoints
  // static const String baseApiUrl = 'https://sahalat.quadrocloud.net/api';
  // static const String baseApiUrl = 'http://10.0.2.2:8000/api';
  static const String baseApiUrl = 'http://192.168.8.102/sahalat-api-2/public/api';
  
  // Phone Number Formats
  static const String saudiPhonePrefix = '+966';
  static const String egyptPhonePrefix = '+20';
  
  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
  
  // Page Transitions
  static const Duration pageTransitionDuration = Duration(milliseconds: 300);
  
  // Local Storage Keys
  static const String authTokenKey = 'auth_token';
  static const String userDataKey = 'user_data';
  static const String languageKey = 'language';
  static const String themeKey = 'theme_mode';
  static const String onboardingKey = 'onboarding_completed';
  
  // OTP Configuration
  static const int otpLength = 6;
  static const Duration otpTimeout = Duration(seconds: 60);
  
  // Saudi Emergency Numbers
  static const Map<String, String> saudiEmergencyNumbers = {
    'police': '999',
    'ambulance': '997',
    'fire': '998',
    'traffic': '993',
    'gas_leak': '933',
    'electricity': '933',
  };
  
  // Egypt Emergency Numbers
  static const Map<String, String> egyptEmergencyNumbers = {
    'police': '122',
    'ambulance': '123',
    'fire': '180',
    'traffic': '128',
    'tourist_police': '126',
  };
  
  // App Support
  static const String supportPhoneSaudi = '+966501234567';
  static const String supportPhoneEgypt = '+201012345678';
  static const String supportEmail = 'support@sahlat.com';
  static const String websiteUrl = 'https://sahlat.com';
  
  // Payment Methods
  static const List<String> supportedPaymentMethods = [
    'apple_pay',
    'mada',
    'visa',
    'mastercard',
    'stc_pay',
    'urpay',
    'cash_on_delivery',
  ];
  
  // Delivery Configuration
  static const double defaultDeliveryRadius = 50.0; // km
  static const Duration estimatedDeliveryTime = Duration(hours: 2);
  
  // Map Configuration
  static const double defaultMapZoom = 15.0;
  static const double trackingMapZoom = 17.0;
  
  // Image Configuration
  static const double maxImageSize = 5.0; // MB
  static const List<String> supportedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];
  
  // Chat Configuration
  static const int maxMessageLength = 500;
  static const Duration typingIndicatorTimeout = Duration(seconds: 3);
  
  // Categories
  static const List<String> mainCategories = [
    'livestock',
    'fodder',
    'food',
    'water',
    'transport',
    'veterinary',
  ];
  
  // Countries
  static const List<Map<String, String>> supportedCountries = [
    {
      'code': 'SA',
      'name': 'Saudi Arabia',
      'nameAr': 'المملكة العربية السعودية',
      'phonePrefix': '+966',
      'flag': '🇸🇦',
    },
    {
      'code': 'EG',
      'name': 'Egypt',
      'nameAr': 'مصر',
      'phonePrefix': '+20',
      'flag': '🇪🇬',
    },
  ];
}