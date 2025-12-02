import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v1/constants/app_constants.dart';
import 'package:v1/models/auth_user.dart';
import 'package:v1/repositories/auth_repository.dart';
import 'package:v1/screens/auth/welcome_screen.dart';
import 'package:v1/widgets/help_support_screen.dart';
import 'package:v1/widgets/notifications_screen.dart';
import 'package:v1/widgets/privacy_security_screen.dart';
import 'package:v1/widgets/settings_screen.dart';
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool loading = false;
  int tapIndex=2;
  String monthsWithUs = "";
  AuthUser? currentUser = AuthUser(
      id:'',
      name:'',
      email:'',
      national_id:'',
      imageUrl:'',
      phone:'',
      car_type:'',
      rating:'',
      reviewCount:'',
      withLoading:'',
      password:'',
      car_letters:'',
      car_numbers:'',
      total_orders:'',
      cancel_rate: ""
    );
  async()async{
    currentUser = await AuthRepository().getCurrentUser();
    var prefs =await SharedPreferences.getInstance();
    setState(() {
      monthsWithUs = prefs.getString('months_with_us')??"1";
    });
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    async();
    
  }
  @override
  Widget build(BuildContext context) {
    final brightness = MediaQuery.of(context).platformBrightness;
    // final isDark = brightness == Brightness.dark;
    final isDark = false;
    return SafeArea(
      child: SingleChildScrollView(
        child: currentUser==null?CircularProgressIndicator():Column(
          children: [

            /// ================================
            /// HEADER
            /// ================================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [const Color(0xff0c2038), const Color(0xff0f2944)]
                      : [const Color(0xff0f233d), const Color(0xff1f3250)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    "الحساب",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    "معلومات حسابك وإعداداتك",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

            /// ================================
            /// GREETING BOX
            /// ================================
            // Container(
            //   margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            //   padding: const EdgeInsets.all(20),
            //   decoration: BoxDecoration(
            //     color: const Color(0xff00c569),
            //     borderRadius: BorderRadius.circular(18),
            //   ),
            //   child: Row(
            //     children: [
            //       Icon(Icons.rocket_launch, color: Colors.white, size: 50),
            //       const SizedBox(width: 14),
            //       Expanded(
            //         child: Column(
            //           crossAxisAlignment: CrossAxisAlignment.start,
            //           children: const [
            //             Text(
            //               "صباح الخير 🌤",
            //               style: TextStyle(color: Colors.white, fontSize: 16),
            //             ),
            //             SizedBox(height: 6),
            //             Text(
            //               "ابدأ اليوم الآن لاستقبال الطلبات الجديدة",
            //               style: TextStyle(color: Colors.white, fontSize: 14),
            //             ),
            //           ],
            //         ),
            //       ),
            //       Container(
            //         padding: const EdgeInsets.all(12),
            //         decoration: const BoxDecoration(
            //           shape: BoxShape.circle,
            //           color: Colors.white,
            //         ),
            //         child: Icon(Icons.play_arrow, color: Colors.green, size: 28),
            //       )
            //     ],
            //   ),
            // ),

            /// ================================
            /// USER CARD
            /// ================================
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xff1e1e1e) : Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentUser!.name,
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          currentUser!.phone,
                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                        ),
                      ],
                    ),
                  ),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.orange, size: 20),
                          SizedBox(width: 5),
                          Text(
                            currentUser!.rating.toString(),
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text("0 طلب مكتمل"),
                    ],
                  ),
                  const SizedBox(width: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xffe1e4ff),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: const Icon(Icons.person, size: 32, color: Colors.blue),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            /// ================================
            /// STATS ROW
            /// ================================
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(vertical: 22),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xff1d1d1d) : Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Text(monthsWithUs,
                            style: TextStyle(
                                color: Colors.purple,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text("أشهر معنا",
                            style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text("${currentUser!.cancel_rate} %",
                            style: TextStyle(
                                color: Colors.green,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text("معدل الإلغاء",
                            style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(currentUser!.total_orders,
                            style: TextStyle(
                                color: Colors.blue,
                                fontSize: 20,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text("إجمالي الطلبات",
                            style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// ================================
            /// TABS
            /// ================================
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        tapIndex = 0;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      height: 55,
                      decoration: BoxDecoration(
                        color:tapIndex==0? const Color(0xff0066ff) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.time_to_leave, color: tapIndex != 0?Colors.grey.shade600:Colors.white),
                          const SizedBox(width: 6),
                          Text(
                            "الرحلات",
                            style: TextStyle(
                              color:tapIndex==0?Colors.white: Colors.grey.shade600
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        tapIndex = 1;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      height: 55,
                      decoration: BoxDecoration(
                        color: tapIndex==1?const Color(0xff0066ff) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.account_balance_wallet, color:tapIndex==1?Colors.white: Colors.grey.shade600),
                          const SizedBox(width: 6),
                          Text(
                            "المحفظة",
                            style: TextStyle(
                              color:tapIndex==1?Colors.white: Colors.grey.shade600
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        tapIndex = 2;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      height: 55,
                      decoration: BoxDecoration(
                        color:tapIndex==2? const Color(0xff0066ff):Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.person, color:tapIndex==2? Colors.white:Colors.grey),
                          SizedBox(width: 6),
                          Text("الحساب", style: TextStyle(color: tapIndex==2? Colors.white:Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            
            if(tapIndex==2)
            ...buildAccountWidgets(isDark),
            if(tapIndex == 1)
            WalletScreen(),
            if(tapIndex==0)
            TripsScreen()
          ],
        ),
      ),
    );
  }
  // List<Widget> buildWalletWidgets(){
  //   return 
  // }
  List<Widget> buildAccountWidgets(isDark){
    return [
      /// ================================
      /// ACCOUNT INFO
      /// ================================
      Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff1d1d1d) : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("معلومات الحساب",
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 15),

            Text("الاسم", style: TextStyle(color: Colors.grey)),
            SizedBox(height: 4),
            Text(currentUser!.name, style: TextStyle(fontSize: 16)),
            SizedBox(height: 12),

            Text("رقم الجوال", style: TextStyle(color: Colors.grey)),
            SizedBox(height: 4),
            Text(currentUser!.phone, style: TextStyle(fontSize: 16)),
            SizedBox(height: 12),

            Text("البريد الإلكتروني", style: TextStyle(color: Colors.grey)),
            SizedBox(height: 4),
            Text(currentUser!.email, style: TextStyle(fontSize: 16)),
            SizedBox(height: 12),

            // Text("المنطقة", style: TextStyle(color: Colors.grey)),
            // SizedBox(height: 4),
            // Text("الرياض", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),

      const SizedBox(height: 20),

      /// ================================
      /// VEHICLE INFO
      /// ================================
      Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff1d1d1d) : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("معلومات المركبة",
                style:
                    TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 15),

            Text("نوع المركبة", style: TextStyle(color: Colors.grey)),
            SizedBox(height: 4),
            Text(currentUser!.car_type, style: TextStyle(fontSize: 16)),
            SizedBox(height: 12),

            Text("رقم اللوحة", style: TextStyle(color: Colors.grey)),
            SizedBox(height: 4),
            Text("${currentUser!.car_numbers} ${currentUser!.car_letters}", style: TextStyle(fontSize: 16)),
          ],
        ),
      ),

      const SizedBox(height: 20),

      /// ================================
      /// SERVICE BOX
      /// ================================
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: const Color(0xffdfeaff),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Row(
              children: [
                Icon(Icons.local_shipping, color: Colors.blue),
                SizedBox(width: 10),
                Text("خدمة التنزيل والتحميل",
                    style: TextStyle(fontSize: 16)),
              ],
            ),
            SizedBox(height: 10),
            Text(
                "تم تفعيل الخدمة لزيادة فرصك في قبول الطلبات",
                style: TextStyle(color: Colors.black87)),
            SizedBox(height: 6),
            Text(
                "💡 نصيحة: تفعيل هذه الخدمة يمكن أن يزيد من أرباحك بنسبة تصل إلى 25%",
                style: TextStyle(color: Colors.black54)),
          ],
        ),
      ),

      const SizedBox(height: 20),

      /// ================================
      /// SETTINGS LIST
      /// ================================
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 12),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xff1d1d1d) : Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [

            GestureDetector(
              onTap:(){
                  Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsScreen(),));
              },
              child:_settingsItem(Icons.settings, "الإعدادات")
            ),
            GestureDetector(
              onTap:(){
                Navigator.of(context).push(MaterialPageRoute(builder: (context)=>NotificationsPage()));
              },
              child:_settingsItem(Icons.notifications, "الإشعارات")
            ),
            GestureDetector(
              onTap:(){
                Navigator.of(context).push(MaterialPageRoute(builder: (context)=>HelpSupportScreen()));
              },
              child:_settingsItem(Icons.help, "المساعدة والدعم")
            ),
            GestureDetector(
              onTap:(){
                Navigator.of(context).push(MaterialPageRoute(builder: (context)=>PrivacySecurityScreen()));
              },
              child:_settingsItem(Icons.shield, "الخصوصية والأمان")
            ),
            GestureDetector(
              onTap:(){},
              child:_settingsItem(Icons.description, "سياسة الخصوصية")
            ),
            GestureDetector(
              onTap:(){},
              child:_settingsItem(Icons.list, "الشروط والأحكام")
            ),

            const SizedBox(height: 12),
            TextButton(
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                overlayColor: Colors.grey[400]
              ),
              onPressed: ()async{
                setState(() {
                  loading = true;
                });
                await AuthRepository(baseUrl: AppConstants.baseApiUrl).logout();
                Navigator.of(context).pop();
                Navigator.push(context, MaterialPageRoute(builder: (context)=>WelcomeScreen()));
                setState(() {
                  loading=false;
                });
              },
              child: loading?CircularProgressIndicator(color: Colors.red.shade400,):Text(
                "تسجيل الخروج",
                style: TextStyle(
                  color: Colors.red.shade400,
                  fontSize: 17,
                  fontWeight: FontWeight.bold
                )
              ),
            )
          ],
        ),
      ),

      const SizedBox(height: 35),
    ];
  }
  /// Setting item row (inline)
  Widget _settingsItem(IconData icon, String title) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue),
          const SizedBox(width: 14),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 16))),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double profitsTotal = 0.0;
  double weeklyProfits = 0.0;
  double dailyProfits = 0.0;
  double pendingWithdrawals = 0.0;
  String paymentType = 'حساب بنكي';
  String paymentIBAN = '1234 ***** **** 1234';
  double meanProfitPerOrder = 0.0;
  double maxProfit = 0.0;
  double totalTips = 0.0;

  @override
  void initState() {
    super.initState();
    _loadPrefsData();
  }

  Future<void> _loadPrefsData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      profitsTotal = prefs.getDouble('profits_total') ?? 0.0;
      weeklyProfits = prefs.getDouble('weekly_profits') ?? 0.0;
      dailyProfits = prefs.getDouble('daily_profits') ?? 0.0;
      pendingWithdrawals = prefs.getDouble('pending_withdrawals') ?? 0.0;
      paymentType = prefs.getString('payment_type') ?? 'حساب بنكي';
      paymentIBAN = prefs.getString('payment_IBAN') ?? '1234 ***** **** 1234';
      meanProfitPerOrder = prefs.getDouble('mean_profit_per_order') ?? 0.0;
      maxProfit = prefs.getDouble('max_profit') ?? 0.0;
      totalTips = prefs.getDouble('total_tips') ?? 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("إجمالي الأرباح", style: TextStyle(color: Colors.white, fontSize: 16)),
                  const SizedBox(height: 25),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("${profitsTotal.toStringAsFixed(2)} ﷼", style: TextStyle(
                          color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                      Icon(Icons.currency_exchange, color: Colors.white, size: 40),
                    ],
                  ),
                  const SizedBox(height: 25),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: const Color(0xff0C944A),
                              borderRadius: BorderRadius.circular(10)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("أرباح الأسبوع", style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                              SizedBox(height: 10),
                              Text("${weeklyProfits.toStringAsFixed(2)} ﷼",
                                  style: TextStyle(color: Colors.white, fontSize: 18)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                              color: const Color(0xff0C944A),
                              borderRadius: BorderRadius.circular(10)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("أرباح اليوم", style: TextStyle(
                                  color: Colors.white70, fontSize: 14)),
                              SizedBox(height: 10),
                              Text("${dailyProfits.toStringAsFixed(2)} ﷼",
                                  style: TextStyle(color: Colors.white, fontSize: 18)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // السحوبات المعلقة
            Container(
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xffFFF6DA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("السحوبات المعلقة", style: TextStyle(color: Colors.black, fontSize: 16)),
                  Text("${pendingWithdrawals.toStringAsFixed(2)} ﷼",
                      style: TextStyle(color: Colors.orange, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            // سحب
            Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text("سحب", style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 20),
            // طرق الدفع
            Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Text("طرق الدفع", style: TextStyle(fontSize: 16, color: Colors.black87)),
                  ),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: const Color(0xffF7F7F7),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.credit_card, color: Colors.blue),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(paymentType, style: TextStyle(fontSize: 15, color: Colors.black87)),
                            Text(paymentIBAN, style: TextStyle(color: Colors.grey, fontSize: 13)),
                          ],
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.edit, color: Colors.white, size: 20),
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
            const SizedBox(height: 20),
            // إحصائيات الأرباح
            Container(
              width: double.infinity,
              margin: const EdgeInsets.all(12),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("إحصائيات الأرباح", style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("متوسط الربح لكل طلب:", style: TextStyle(fontSize: 15)),
                      Text("${meanProfitPerOrder.toStringAsFixed(2)} ﷼"),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("أعلى ربح:", style: TextStyle(fontSize: 15)),
                      Text("${maxProfit.toStringAsFixed(2)} ﷼"),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("إجمالي الإكراميات: ", style: TextStyle(fontSize: 15)),
                      Text("${totalTips.toStringAsFixed(2)} ﷼"),
                    ],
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

class TripsScreen extends StatefulWidget {
  const TripsScreen({Key? key}) : super(key: key);
  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  int previousTripsCount = 0;

  @override
  void initState() {
    super.initState();
    _loadPrefsData();
  }

  Future<void> _loadPrefsData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      previousTripsCount = prefs.getInt('previous_trips_count') ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                              color: const Color(0xffE8F2FF), borderRadius: BorderRadius.circular(50)),
                          child: Text(
                            "$previousTripsCount",
                            style: TextStyle(
                                color: Color(0xff007BFF), fontSize: 14, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const Text(
                          "الرحلات السابقة",
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    Center(
                      child: Column(
                        children: [
                          Text("🚗", style: TextStyle(fontSize: 50)),
                          const SizedBox(height: 15),
                          Text("لا توجد رحلات مكتملة بعد",
                              style: TextStyle(fontSize: 15, color: Colors.black54)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}