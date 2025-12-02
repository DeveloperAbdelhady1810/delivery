import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({Key? key}) : super(key: key);

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  String selectedFilter = 'اليوم';
  
  // Switch states
  bool twoFactorEnabled = true;
  bool locationEnabled = false;
  bool remoteLogoutEnabled = false;
  bool activitySharingEnabled = true;
  bool activityTrackingEnabled = false;
  bool dataRestrictionEnabled = true;

  // SharedPreferences keys
  static const String _keyTwoFactor = 'two_factor_enabled';
  static const String _keyLocation = 'location_enabled';
  static const String _keyRemoteLogout = 'remote_logout_enabled';
  static const String _keyActivitySharing = 'activity_sharing_enabled';
  static const String _keyActivityTracking = 'activity_tracking_enabled';
  static const String _keyDataRestriction = 'data_restriction_enabled';
  static const String _keySelectedFilter = 'selected_filter';

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // Load all saved preferences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      twoFactorEnabled = prefs.getBool(_keyTwoFactor) ?? true;
      locationEnabled = prefs.getBool(_keyLocation) ?? false;
      remoteLogoutEnabled = prefs.getBool(_keyRemoteLogout) ?? false;
      activitySharingEnabled = prefs.getBool(_keyActivitySharing) ?? true;
      activityTrackingEnabled = prefs.getBool(_keyActivityTracking) ?? false;
      dataRestrictionEnabled = prefs.getBool(_keyDataRestriction) ?? true;
      selectedFilter = prefs.getString(_keySelectedFilter) ?? 'اليوم';
    });
  }

  // Save individual preference
  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  // Save filter preference
  Future<void> _saveFilterPreference(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySelectedFilter, value);
  }

  Map<String, dynamic> getSecurityData() {
    switch (selectedFilter) {
      case 'اليوم':
        return {'activeSessions': 3, 'securityLevel': 95};
      case 'هذا الأسبوع':
        return {'activeSessions': 5, 'securityLevel': 92};
      case 'هذا الشهر':
        return {'activeSessions': 8, 'securityLevel': 88};
      default:
        return {'activeSessions': 3, 'securityLevel': 95};
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = getSecurityData();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFE53935), Color(0xFFFF6F00)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.security, color: Colors.white, size: 24),
                                  SizedBox(width: 8),
                                  Text(
                                    'الخصوصية والأمان',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text(
                                'حماية حسابك وبياناتك',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      
                      // // Filter Tabs
                      // Container(
                      //   padding: EdgeInsets.all(4),
                      //   decoration: BoxDecoration(
                      //     color: Colors.white.withOpacity(0.2),
                      //     borderRadius: BorderRadius.circular(30),
                      //   ),
                      //   child: Row(
                      //     children: [
                      //       _buildFilterTab('اليوم'),
                      //       _buildFilterTab('هذا الأسبوع'),
                      //       _buildFilterTab('هذا الشهر'),
                      //     ],
                      //   ),
                      // ),
                    ],
                  ),
                ),

                SizedBox(height: 16),

                // Account Security Status Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.green[200]!),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.check_circle, color: Colors.green[700], size: 28),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'حسابك محمي',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[800],
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Icon(Icons.devices, color: Colors.green[600], size: 16),
                                  SizedBox(width: 6),
                                  Text(
                                    '${data['activeSessions']} جلسات فعالّة',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.green[700],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          children: [
                            Text(
                              '${data['securityLevel']}%',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
                              ),
                            ),
                            Text(
                              'نسبة الأمان',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.green[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // Security Features Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'ميزات الأمان',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        _buildSecurityFeature(
                          icon: Icons.security,
                          title: 'المصادقة الثنائية',
                          subtitle: 'استخدام الرسالة والبريد للتحقق من الهوية',
                          status: 'مفعل',
                          statusColor: Colors.green,
                          value: twoFactorEnabled,
                          onChanged: (val) {
                            setState(() => twoFactorEnabled = val);
                            _savePreference(_keyTwoFactor, val);
                          },
                        ),
                        Divider(height: 1),
                        _buildSecurityFeature(
                          icon: Icons.location_on,
                          title: 'تحديد الموقع',
                          subtitle: 'تتبع وتأمين موقع المستخدم',
                          status: 'موصى به',
                          statusColor: Colors.orange,
                          value: locationEnabled,
                          onChanged: (val) {
                            setState(() => locationEnabled = val);
                            _savePreference(_keyLocation, val);
                          },
                        ),
                        Divider(height: 1),
                        _buildSecurityFeature(
                          icon: Icons.lock,
                          title: 'إغلاق الحساب عن بُعد',
                          subtitle: 'تسجيل الخروج من جميع الأجهزة عند الطلب',
                          status: 'مطلوب',
                          statusColor: Colors.red,
                          value: remoteLogoutEnabled,
                          onChanged: (val) {
                            setState(() => remoteLogoutEnabled = val);
                            _savePreference(_keyRemoteLogout, val);
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // Privacy Settings Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'إعدادات الخصوصية',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        _buildSecurityFeature(
                          icon: Icons.share,
                          title: 'مشاركة النشاط',
                          subtitle: 'السماح بمشاركة نشاطك مع الشبكة',
                          status: 'مطلوب',
                          statusColor: Colors.red,
                          value: activitySharingEnabled,
                          onChanged: (val) {
                            setState(() => activitySharingEnabled = val);
                            _savePreference(_keyActivitySharing, val);
                          },
                        ),
                        Divider(height: 1),
                        _buildSecurityFeature(
                          icon: Icons.track_changes,
                          title: 'تتبع النشاط',
                          subtitle: 'تتبع وتأمين أنشطة حساب المستخدم',
                          status: 'غير مفعل',
                          statusColor: Colors.grey,
                          value: activityTrackingEnabled,
                          onChanged: (val) {
                            setState(() => activityTrackingEnabled = val);
                            _savePreference(_keyActivityTracking, val);
                          },
                        ),
                        Divider(height: 1),
                        _buildSecurityFeature(
                          icon: Icons.data_usage,
                          title: 'تقييد البيانات',
                          subtitle: 'تقييد استخدام بياناتك خارج التطبيق',
                          status: 'مطلوب',
                          statusColor: Colors.red,
                          value: dataRestrictionEnabled,
                          onChanged: (val) {
                            setState(() => dataRestrictionEnabled = val);
                            _savePreference(_keyDataRestriction, val);
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // Data Management Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'إدارة البيانات',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ),
                        _buildDataManagementItem(
                          icon: Icons.lock_reset,
                          iconColor: Colors.blue,
                          title: 'تغيير كلمة المرور',
                          subtitle: 'يجب تغييرها كل 90 يوم',
                        ),
                        Divider(height: 1),
                        _buildDataManagementItem(
                          icon: Icons.devices,
                          iconColor: Colors.green,
                          title: 'الأجهزة المسجّلة',
                          subtitle: 'عرض الجلسات الحالية',
                        ),
                        Divider(height: 1),
                        _buildDataManagementItem(
                          icon: Icons.history,
                          iconColor: Colors.purple,
                          title: 'سجل النشاط',
                          subtitle: 'عرض كل نشاطات الحساب',
                        ),
                        Divider(height: 1),
                        _buildDataManagementItem(
                          icon: Icons.delete_forever,
                          iconColor: Colors.red,
                          title: 'حذف الحساب',
                          subtitle: 'سيتم حذف كل البيانات نهائيًا',
                          isDanger: true,
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // Security Tips Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'نصائح أمنية',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 16),
                        _buildSecurityTip('لا تشارك رمز OTP مع أي شخص'),
                        _buildSecurityTip('استخدم كلمة مرور قوية'),
                        _buildSecurityTip('تأكد من تحديث بريدك'),
                        _buildSecurityTip('تحقق من الأجهزة باستمرار'),
                        _buildSecurityTip('فعّل المصادقة الثنائية'),
                        _buildSecurityTip('لا تفتح روابط مجهولة'),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // Important Warning Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.red[200]!),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.warning, color: Colors.red[700], size: 24),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'تنبيه مهم:',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[800],
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'لا تشارك أي رمز تحقق مثل رمز OTP أو كلمة المرور. لا تتعاون مع أي جهة تدّعي تمثيل الدعم الفني.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.red[700],
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                // Report Security Problem Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[600],
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.report_problem, color: Colors.white, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'الإبلاغ عن مشكلة أمنية',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTab(String text) {
    final isSelected = selectedFilter == text;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedFilter = text;
          });
          _saveFilterPreference(text);
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white.withOpacity(0.3) : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSecurityFeature({
    required IconData icon,
    required String title,
    required String subtitle,
    required String status,
    required Color statusColor,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: statusColor, size: 22),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.green,
          ),
        ],
      ),
    );
  }

  Widget _buildDataManagementItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    bool isDanger = false,
  }) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDanger ? Colors.red : Colors.black87,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_left, color: Colors.grey[400], size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSecurityTip(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 18),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.black87,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
