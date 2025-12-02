import 'package:flutter/material.dart';
import 'package:v1/models/app_settings.dart';
import 'package:v1/repositories/settings_repository.dart';
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool darkmode = false;
  bool appVolume = false;
  bool vibration = false;
  bool autoAcceptOrders = false;
  bool offlineMode = false;
  bool dataSaver = false;
  late AppSettings settings;
  updateSettings(){
    setState(() {
      settings = AppSettings(
        isDark: darkmode,
        appSounds: appVolume,
        vibrations: vibration,
        trackLocation: true,
        autoAcceptOrders: autoAcceptOrders,
        offlineMode: offlineMode,
        dataSaver: dataSaver
      );
    });
    return settings;
  }
  async()async{
    settings = await SettingsRepository().load();
    setState(() {
      darkmode = settings.isDark;
      appVolume = settings.appSounds;
      vibration = settings.vibrations;
      autoAcceptOrders = settings.autoAcceptOrders;
      offlineMode = settings.offlineMode;
      dataSaver = settings.dataSaver;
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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF4F5F7),

        body: SingleChildScrollView(
          child: Column(
            children: [

              // ------------------------------------------------------
              // HEADER
              // ------------------------------------------------------
              Container(
                width: double.infinity,
                padding: const EdgeInsets.only(top: 55, bottom: 25),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xff7B00FF), Color(0xffC400FF)],
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "الإعدادات ⚙",
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold),
                          ),
                          GestureDetector(
                            onTap: () {
                              Navigator.pop(context);
                            },
                            child: Icon(Icons.arrow_forward_ios,
                                color: Colors.white, size: 18),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 6),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        "تخصيص تفضيلاتك",
                        style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w400),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              // ------------------------------------------------------
              // SECTION: العام
              // ------------------------------------------------------
              settingsSectionTitle("العامة"),

              settingsTile(
                title: "اللغة",
                subtitle: "العربية",
                icon: Icons.language,
              ),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.nights_stay, color: Colors.purple, size: 22),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("الوضع الليلي",
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                            
                          ],
                        )
                      ],
                    ),
                    Switch(
                      value: darkmode,
                      activeThumbColor: Colors.green,
                      onChanged: (v) async{
                        setState(() {
                          darkmode = v;
                        });
                        await SettingsRepository().save(updateSettings());
                      },
                    )
                  ],
                ),
              ),

              
              // settingsSwitchTile(
              //   title: "الوضع الليلي",
              //   icon: Icons.nights_stay,
              //   isActive: darkmode,
              // ),

              const SizedBox(height: 20),

              // ------------------------------------------------------
              // SECTION: الصوت والاهتزاز
              // ------------------------------------------------------
              settingsSectionTitle("الصوت والاهتزاز"),

              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.volume_up, color: Colors.purple, size: 22),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("أصوات التطبيق",
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                            
                          ],
                        )
                      ],
                    ),
                    Switch(
                      value: appVolume,
                      activeThumbColor: Colors.green,
                      onChanged: (v) async {
                        setState(() {
                          appVolume = v;
                        });
                        await SettingsRepository().save(updateSettings());
                      },
                    )
                  ],
                ),
              ),
              // settingsSwitchTile(
              //   title: "أصوات التطبيق",
              //   icon: Icons.volume_up,
              //   isActive: true,
              // ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.vibration, color: Colors.purple, size: 22),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("الاهتزاز",
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                            
                          ],
                        )
                      ],
                    ),
                    Switch(
                      value: vibration,
                      activeThumbColor: Colors.green,
                      onChanged: (v) async {
                        setState(() {
                          vibration = v;
                        });
                        await SettingsRepository().save(updateSettings());
                      },
                    )
                  ],
                ),
              ),
              // settingsSwitchTile(
              //   title: "الاهتزاز",
              //   icon: Icons.vibration,
              //   isActive: false,
              // ),

              const SizedBox(height: 20),

              // ------------------------------------------------------
              // SECTION: الموقع والطلبات
              // ------------------------------------------------------
              settingsSectionTitle("الموقع والطلبات"),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.location_on_outlined, color: Colors.purple, size: 22),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("قبول تلقائي للطلبات",
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                            Text("قبول الطلبات المطابقة لتفضيلاتك",
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                          ],
                        )
                      ],
                    ),
                    Switch(
                      value: autoAcceptOrders,
                      activeThumbColor: Colors.green,
                      onChanged: (v) async {
                        setState(() {
                          autoAcceptOrders = v;
                        });
                        await SettingsRepository().save(updateSettings());
                      },
                    )
                  ],
                ),
              ),
              // settingsSwitchTile(
              //   title: "قبول تلقائي للطلبات",
              //   subtitle: "قبول الطلبات المطابقة لتفضيلاتك",
              //   icon: Icons.location_on_outlined,
              //   isActive: false,
              // ),

              const SizedBox(height: 20),

              // ------------------------------------------------------
              // SECTION: البيانات والتخزين
              // ------------------------------------------------------
              settingsSectionTitle("البيانات والتخزين"),

              // settingsSwitchTile(
              //   title: "وضع عدم الاتصال",
              //   icon: Icons.wifi_off,
              //   isActive: true,
              // ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.wifi_off, color: Colors.purple, size: 22),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("وضع عدم الاتصال",
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                            
                          ],
                        )
                      ],
                    ),
                    Switch(
                      value: offlineMode,
                      activeThumbColor: Colors.green,
                      onChanged: (v) async {
                        setState(() {
                          offlineMode = v;
                        });
                        await SettingsRepository().save(updateSettings());
                      },
                    )
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.nights_stay, color: Colors.purple, size: 22),
                        const SizedBox(width: 15),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("توفير البيانات",
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600)),
                            Text("تقليل استخدام البيانات",
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 13)),
                            
                          ],
                        )
                      ],
                    ),
                    Switch(
                      value: dataSaver,
                      activeThumbColor: Colors.green,
                      onChanged: (v) async {
                        setState(() {
                          dataSaver = v;
                        });
                        await SettingsRepository().save(updateSettings());
                      },
                    )
                  ],
                ),
              ),
              // settingsSwitchTile(
              //   title: "توفير البيانات",
              //   subtitle: "تقليل استخدام البيانات",
              //   icon: Icons.data_saver_off,
              //   isActive: false,
              // ),

              const SizedBox(height: 20),

              // ------------------------------------------------------
              // RESET BUTTON
              // ------------------------------------------------------
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 15),
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xffFFE8E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Center(
                  child: Text(
                    "إعادة تعيين الإعدادات 🔄",
                    style: TextStyle(
                        color: Color(0xffD90000),
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // ------------------------------------------------------
              // FOOTER
              // ------------------------------------------------------
              Column(
                children: [
                  Text(
                    "📱",
                    style: TextStyle(
                      fontSize: 55
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    "سهلات - السائق",
                    style:
                        TextStyle(color: Colors.black54, fontSize: 14),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ----------------------------------------------------------------------
  // REUSABLE WIDGETS (Inside same file as requested)
  // ----------------------------------------------------------------------

  Widget settingsSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xff2E3A59)),
          ),
        ],
      ),
    );
  }

  // Row with icon + text + arrow
  Widget settingsTile({
    required String title,
    String? subtitle,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blueAccent, size: 22),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 13)),
                ],
              )
            ],
          ),
          const Icon(Icons.arrow_forward_ios,
              color: Colors.black26, size: 17),
        ],
      ),
    );
  }

  // Tile with Switch
  Widget settingsSwitchTile({
    required String title,
    String? subtitle,
    required IconData icon,
    required bool isActive,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.purple, size: 22),
              const SizedBox(width: 15),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 13)),
                ],
              )
            ],
          ),
          Switch(
            value: isActive,
            activeThumbColor: Colors.green,
            onChanged: (v) {
              setState(() {
                isActive = v;
              });
            },
          )
        ],
      ),
    );
  }
}