import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v1/constants/app_constants.dart';
import 'package:v1/models/auth_user.dart';
import 'package:v1/repositories/auth_repository.dart';
import 'package:v1/screens/account/account_screen.dart';
import 'package:v1/screens/earnings/earnings_screen.dart';
import 'package:v1/screens/stats/stats_screen.dart';
import 'package:v1/widgets/map_widget.dart';
import 'package:v1/widgets/order_list.dart';
import 'package:v1/widgets/orders_screen.dart';
import 'package:v1/widgets/start_day_popup.dart';
import 'package:http/http.dart' as http;
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool isExpanded = false;
  bool isStarted = false;
  int screenIndex = 0;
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
  
  async()async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if(prefs.getString("day")!=null){
      setState(() {
        isStarted=true;
      });
      http.Response response = await http.post(
        Uri.parse(
          "${AppConstants.baseApiUrl}/delivery/login"
        ),
        body: {
          "phone":_formatPhoneNumber((await AuthRepository().getCurrentUser())!.phone).replaceAll(" ", "")
        }
      );
      if (response.statusCode == 200) {
        await AuthRepository(baseUrl: AppConstants.baseApiUrl).storeLogin(json.decode(response.body)['user']);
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
    }
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    async();
  }
  @override
  Widget build(BuildContext context) {
    
    final screenHeight = MediaQuery.of(context).size.height -70;
    List screens = [
      [
        SizedBox(
          height: !isExpanded?  screenHeight*0.6:screenHeight*0.4,
          child: MapScreen(
            screenheight: !isExpanded?  screenHeight*0.6:screenHeight*0.4,
          )
        ),
        // Spacer(),
        Container(
          height: !isExpanded?  screenHeight*0.4:screenHeight*0.6,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            border: BoxBorder.all(color: Colors.transparent)
          ),
          child: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isExpanded = !isExpanded;
                    });
                  },
                  child: Container(
                    height: 15,
                    color: const Color.fromARGB(0, 76, 175, 79),
                    width: double.infinity,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Container(
                          margin: const EdgeInsets.only(top: 10),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(164, 158, 158, 158),
                            borderRadius: BorderRadius.circular(50)
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
                        )
                      ],
                    ),
                  ),
                ),
                !isStarted? NoOrdersScreen(
                  
                ):OrdersScreen(),
              ],
            ),
          )
        ),
        _bottomNav()
      ],

      [
        
        EarningsPage(),
        // Spacer(),
        _bottomNav()
      ],

      [
        StatisticsScreen(),
        // Spacer(),
        _bottomNav()
      ],

      [
        ProfilePage(),
        // Spacer(),
        _bottomNav()
      ]
    ];
    List<Widget> _buildDayScreen(screenHeight){
      return screens[screenIndex];
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        // backgroundColor: Colors.grey,
        body: SizedBox(
          height: MediaQuery.of(context).size.height,
          child: !isStarted?Column(
            children: _buildStartDayWidgets(screenHeight)
          ):SingleChildScrollView(
            child: Column(
              children: _buildDayScreen(screenHeight),
            ),
          ),
        ),
      ),
    );
  }
  List<Widget> _buildStartDayWidgets(double screenHeight){
    return [
      Spacer(),
      StartDayPopup(
        onDayStarted:()async{
          AuthUser? user = await AuthRepository().getCurrentUser();

          http.Response response = await http.post(
            Uri.parse(
              "${AppConstants.baseApiUrl}/delivery/start-day"
            ),
            body:{
              "delivery_id": user!.id
            }
          );
          if (response.statusCode ==200) {
            Map jsonedData = json.decode(response.body);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString("day", jsonEncode(jsonedData['day'][0]));
            await prefs.setString("transportorders", jsonEncode(jsonedData['transport_orders']));
            await prefs.setString("orders", jsonEncode(jsonedData['orders']));
            setState(() {
              isStarted = true;
            });
          } else {
            Fluttertoast.showToast(
              msg: "حدث خطأ برجاء التواصل مع الدعم",
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.TOP_RIGHT,
              timeInSecForIosWeb: 1,
              backgroundColor: Colors.red,
              textColor: Colors.white,
              fontSize: 16.0,
            );
          }
          // print(json.decode(response.body));
        }
      ),
      Spacer(),
      Container(
        height: !isExpanded?  screenHeight*0.2:screenHeight*0.6,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          border: BoxBorder.all(color: Colors.transparent)
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    isExpanded = !isExpanded;
                  });
                },
                child: Container(
                  height: 15,
                  color: const Color.fromARGB(0, 76, 175, 79),
                  width: double.infinity,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(
                          color: const Color.fromARGB(164, 158, 158, 158),
                          borderRadius: BorderRadius.circular(50)
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 10),
                      )
                    ],
                  ),
                ),
              ),
              NoOrdersScreen(
                
              ),
            ],
          ),
        )
      ),
      _bottomNav()
    ];
  }
  Widget _bottomNav() {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child:  Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(onTap: (){
            setState(() {
              screenIndex = 3;
            });
          },child: _NavItem("الحساب", Icons.person,screenIndex ==3?true: false)),
          GestureDetector(onTap: (){
            setState(() {
              screenIndex = 2;
            });
          },child: _NavItem("الإحصائيات", Icons.bar_chart,screenIndex == 2? true:false),),
          GestureDetector(onTap: (){
            setState(() {
              screenIndex = 1;
            });
          },child: _NavItem("الأرباح", Icons.currency_exchange,screenIndex == 1? true:false),),
          GestureDetector(onTap: (){
            setState(() {
              screenIndex = 0;
            });
          },child: _NavItem("الرئيسية", Icons.home,screenIndex ==0? true:false),),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;

  const _NavItem(this.label, this.icon, this.active);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: active ? Colors.blue : Colors.grey),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
              color: active ? Colors.blue : Colors.grey, fontSize: 13),
        ),
      ],
    );
  }
}