import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  // Switch states
  bool allNotifications = true;
  bool newOrder = true;
  bool orderUpdates = true;
  bool customerMessages = false;
  bool earningsUpdates = true;
  bool offersRewards = false;
  bool systemAlerts = false;
  bool sound = true;
  bool vibration = false;
  bool doNotDisturb = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // Load saved preferences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      allNotifications = prefs.getBool('allNotifications') ?? true;
      newOrder = prefs.getBool('newOrder') ?? true;
      orderUpdates = prefs.getBool('orderUpdates') ?? true;
      customerMessages = prefs.getBool('customerMessages') ?? false;
      earningsUpdates = prefs.getBool('earningsUpdates') ?? true;
      offersRewards = prefs.getBool('offersRewards') ?? false;
      systemAlerts = prefs.getBool('systemAlerts') ?? false;
      sound = prefs.getBool('sound') ?? true;
      vibration = prefs.getBool('vibration') ?? false;
      doNotDisturb = prefs.getBool('doNotDisturb') ?? false;
    });
  }

  // Save preference
  Future<void> _savePreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  // Toggle all notifications
  void _toggleAllNotifications(bool value) {
    setState(() {
      allNotifications = value;
      // When turning off all notifications, disable all others
      if (!value) {
        newOrder = false;
        orderUpdates = false;
        customerMessages = false;
        earningsUpdates = false;
        offersRewards = false;
        systemAlerts = false;
        sound = false;
        vibration = false;
        doNotDisturb = false;
      }
    });
    _savePreference('allNotifications', value);
    // Save all other states as well
    if (!value) {
      _saveAllPreferences();
    }
  }

  // Save all preferences at once
  Future<void> _saveAllPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('newOrder', newOrder);
    await prefs.setBool('orderUpdates', orderUpdates);
    await prefs.setBool('customerMessages', customerMessages);
    await prefs.setBool('earningsUpdates', earningsUpdates);
    await prefs.setBool('offersRewards', offersRewards);
    await prefs.setBool('systemAlerts', systemAlerts);
    await prefs.setBool('sound', sound);
    await prefs.setBool('vibration', vibration);
    await prefs.setBool('doNotDisturb', doNotDisturb);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F6FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),

            // ================================
            // 🔵 HEADER SECTION
            // ================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xff6A11CB),
                    Color(0xff2575FC),
                  ],
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(onPressed: (){Navigator.pop(context);}, icon: Icon(Icons.arrow_back_ios,color: Colors.white,)),
                   Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "الإشعارات",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "إدارة الإشعارات والتنبيهات",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  Stack(
                    children: [
                      const Icon(Icons.notifications,
                          color: Colors.white, size: 35),
                      Positioned(
                        top: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.red,
                          ),
                          child: const Text(
                            "3",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // ================================
            // 🔵 ALL NOTIFICATIONS SWITCH
            // ================================
            _blueBox(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Switch(
                    value: allNotifications,
                    onChanged: _toggleAllNotifications,
                    activeColor: Colors.white,
                  ),
                  const Row(
                    children: [
                      Text(
                        "جميع الإشعارات",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.notifications_active, color: Colors.white),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // ================================
            // 📌 إشعارات الطلبات
            // ================================
            _sectionHeader("إشعارات الطلبات"),
            _switchTile(
              "طلب جديد",
              Icons.shopping_bag_outlined,
              newOrder,
              (value) {
                setState(() => newOrder = value);
                _savePreference('newOrder', value);
              },
            ),
            _switchTile(
              "تحديثات الطلبات",
              Icons.cyclone_outlined,
              orderUpdates,
              (value) {
                setState(() => orderUpdates = value);
                _savePreference('orderUpdates', value);
              },
            ),
            _switchTile(
              "رسائل العملاء",
              Icons.mail_outline,
              customerMessages,
              (value) {
                setState(() => customerMessages = value);
                _savePreference('customerMessages', value);
              },
            ),

            const SizedBox(height: 10),

            // ================================
            // 💰 الأرباح والمدفوعات
            // ================================
            _sectionHeader("الأرباح والمدفوعات"),
            _switchTile(
              "تحديثات الأرباح",
              Icons.trending_up,
              earningsUpdates,
              (value) {
                setState(() => earningsUpdates = value);
                _savePreference('earningsUpdates', value);
              },
            ),
            _switchTile(
              "العروض والمكافآت",
              Icons.card_giftcard,
              offersRewards,
              (value) {
                setState(() => offersRewards = value);
                _savePreference('offersRewards', value);
              },
            ),

            const SizedBox(height: 10),

            // ================================
            // 🔐 النظام والأمان
            // ================================
            _sectionHeader("النظام والأمان"),
            _switchTile(
              "تنبيهات النظام",
              Icons.security,
              systemAlerts,
              (value) {
                setState(() => systemAlerts = value);
                _savePreference('systemAlerts', value);
              },
            ),

            const SizedBox(height: 10),

            // ================================
            // 🔊 الصوت والاهتزاز
            // ================================
            _sectionHeader("الصوت والاهتزاز"),
            _switchTile(
              "الصوت",
              Icons.volume_up_outlined,
              sound,
              (value) {
                setState(() => sound = value);
                _savePreference('sound', value);
              },
            ),
            _switchTile(
              "الاهتزاز",
              Icons.vibration,
              vibration,
              (value) {
                setState(() => vibration = value);
                _savePreference('vibration', value);
              },
            ),
            _switchTile(
              "عدم الإزعاج",
              Icons.do_not_disturb_on,
              doNotDisturb,
              (value) {
                setState(() => doNotDisturb = value);
                _savePreference('doNotDisturb', value);
              },
            ),

            const SizedBox(height: 20),

            // ================================
            // 🔔 آخر الإشعارات
            // ================================
            _sectionHeader("الإشعارات الأخيرة"),

            _notificationItem(
              icon: Icons.shopping_cart,
              title: "طلب جديد متاح",
              subtitle: "نقل كرتون - 25 كم",
              time: "منذ 5 دقائق",
            ),

            _notificationItem(
              icon: Icons.check_circle,
              title: "تم قبول عرضك",
              subtitle: "العميل أحمد وافق على السعر",
              time: "منذ 15 دقيقة",
            ),

            _notificationItem(
              icon: Icons.monetization_on,
              title: "أرباح جديدة",
              subtitle: "تم إضافة 250 ريال",
              time: "منذ 29 دقيقة",
            ),

            const SizedBox(height: 20),

            // ================================
            // نص التلميح
            // ================================
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.orange),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "تأكد من تمكين الإشعارات الفورية في إعدادات الجهاز للحصول على طلبات جديدة بسرعة.",
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  // ======================================================
  // 🔧 UI HELPERS
  // ======================================================

  Widget _blueBox({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xff3776EA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: child,
    );
  }

  Widget _sectionHeader(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
          color: Color(0xff333333),
        ),
        textAlign: TextAlign.right,
      ),
    );
  }

  Widget _switchTile(
    String title,
    IconData icon,
    bool isActive,
    Function(bool) onChanged,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Switch(
            value: isActive,
            onChanged: onChanged,
          ),
          Row(
            children: [
              Text(title, style: const TextStyle(fontSize: 15)),
              const SizedBox(width: 8),
              Icon(icon, color: Colors.grey.shade700),
            ],
          )
        ],
      ),
    );
  }

  Widget _notificationItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.orange, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                Text(subtitle, textAlign: TextAlign.right),
                const SizedBox(height: 4),
                Text(time,
                    style:
                        TextStyle(color: Colors.grey.shade600, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
