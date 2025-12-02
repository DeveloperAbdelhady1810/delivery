import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_file/open_file.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'dart:typed_data';

class EarningsPage extends StatefulWidget {
  const EarningsPage({Key? key}) : super(key: key);

  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  int selectedTab = 3;
  bool isFuelActive = false;

  // Page data
  double currentBalance = 0.0;
  double meanOrderValue = 0.0;
  double pendingBalance = 0.0;
  double availableBalance = 0.0;
  int totalOrders = 0;

  // Fuel section
  double fuelProfit = 0.0;
  double fuelCost = 0.0;
  double litersUsed = 0.0;
  double distance = 0.0;

  String paymentType = 'حساب بنكي';
  String paymentIBAN = '•••••••4567 SA';

  @override
  void initState() {
    super.initState();
    _initDefaultsIfNeeded();
    _loadData();
  }
  //////////////////////////////////
Future<void> _downloadReportAsPDF() async {
  try {
    // تحميل الخط الذي يدعم العربية
    final font = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Cairo-Bold.ttf'), // أو أي خط عربي آخر
    );
    final regularFont = pw.Font.ttf(
      await rootBundle.load('assets/fonts/Cairo-Regular.ttf'),
    );

    final pdf = pw.Document();

    // بناء صفحة PDF
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                'تقرير الأرباح',
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                  font: font,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 20),
              pw.Text(
                'التاريخ: ${DateTime.now().toString().split('.')[0]}',
                style: pw.TextStyle(font: regularFont, fontSize: 12),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 30),
              // البيانات الرئيسية
              pw.Text(
                'البيانات الرئيسية',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  font: font,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 10),
              _buildPDFRow(
                'الرصيد الحالي',
                '${currentBalance.toStringAsFixed(2)} ر.س',
                font,
                regularFont,
              ),
              _buildPDFRow(
                'متوسط قيمة الطلب',
                '${meanOrderValue.toStringAsFixed(2)} ر.س',
                font,
                regularFont,
              ),
              _buildPDFRow(
                'قيد التحويل',
                '${pendingBalance.toStringAsFixed(2)}',
                font,
                regularFont,
              ),
              _buildPDFRow(
                'رصيد متاح للسحب',
                '${availableBalance.toStringAsFixed(2)}',
                font,
                regularFont,
              ),
              _buildPDFRow(
                'إجمالي الطلبات',
                '$totalOrders',
                font,
                regularFont,
              ),
              pw.SizedBox(height: 20),
              // معلومات طريقة الدفع
              pw.Text(
                'طريقة الدفع',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  font: font,
                ),
                textDirection: pw.TextDirection.rtl,
              ),
              pw.SizedBox(height: 10),
              _buildPDFRow('النوع', paymentType, font, regularFont),
              _buildPDFRow('رقم IBAN', paymentIBAN, font, regularFont),
              pw.SizedBox(height: 20),
              // بيانات الوقود
              if (isFuelActive) ...[
                pw.Text(
                  'بيانات الوقود',
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    font: font,
                  ),
                  textDirection: pw.TextDirection.rtl,
                ),
                pw.SizedBox(height: 10),
                _buildPDFRow(
                  'صافي الربح',
                  '${fuelProfit.toStringAsFixed(2)}',
                  font,
                  regularFont,
                ),
                _buildPDFRow(
                  'تكلفة الوقود',
                  '${fuelCost.toStringAsFixed(2)}',
                  font,
                  regularFont,
                ),
                _buildPDFRow(
                  'اللترات المستخدمة',
                  '${litersUsed.toStringAsFixed(1)} لتر',
                  font,
                  regularFont,
                ),
                _buildPDFRow(
                  'المسافة المقطوعة',
                  '${distance.toStringAsFixed(1)} كم',
                  font,
                  regularFont,
                ),
              ],
            ],
          );
        },
      ),
    );

    // حفظ الملف
    final directory = await getApplicationDocumentsDirectory();
    final filePath =
        '${directory.path}/earnings_report_${DateTime.now().millisecondsSinceEpoch}.pdf';
    final file = File(filePath);
    await file.writeAsBytes(await pdf.save());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'تم تنزيل التقرير بنجاح\n$filePath',
            style: TextStyle(fontSize: 14),
          ),
          duration: Duration(seconds: 4),
          backgroundColor: Colors.green,
        ),
      );
      // فتح الملف تلقائياً
      await OpenFile.open(filePath);
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحميل التقرير: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

// ميثود مساعد لبناء صفوف في PDF مع دعم العربية
pw.Widget _buildPDFRow(
  String label,
  String value,
  pw.Font boldFont,
  pw.Font regularFont,
) {
  return pw.Padding(
    padding: pw.EdgeInsets.symmetric(vertical: 5),
    child: pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          value,
          style: pw.TextStyle(font: regularFont, fontSize: 12),
          textDirection: pw.TextDirection.rtl,
        ),
        pw.Text(
          label,
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
          ),
          textDirection: pw.TextDirection.rtl,
        ),
      ],
    ),
  );
}
////////////////////////////////////
// ميثود مساعد لبناء صفوف في PDF
// pw.Widget _buildPDFRow(String label, String value) {
//   return pw.Row(
//     mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
//     children: [
//       pw.Text(
//         value,
//         textDirection: pw.TextDirection.rtl,
//       ),
//       pw.Text(
//         label,
//         textDirection: pw.TextDirection.rtl,
//         style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
//       ),
//     ],
//   );
// }
  
  Future<void> _initDefaultsIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    // Example keys with default values
    if (!prefs.containsKey("رصيد_اليوم")) prefs.setDouble("رصيد_اليوم", 0.0);
    if (!prefs.containsKey("رصيد_الأسبوع")) prefs.setDouble("رصيد_الأسبوع", 0.0);
    if (!prefs.containsKey("رصيد_الشهر")) prefs.setDouble("رصيد_الشهر", 0.0);
    if (!prefs.containsKey("رصيد_الكل")) prefs.setDouble("رصيد_الكل", 0.0);

    if (!prefs.containsKey("متوسط_قيمة_الطلب")) prefs.setDouble("متوسط_قيمة_الطلب", 0.0);
    if (!prefs.containsKey("قيد_التحويل")) prefs.setDouble("قيد_التحويل", 0.0);
    if (!prefs.containsKey("رصيد_متاح_للسحب")) prefs.setDouble("رصيد_متاح_للسحب", 0.0);
    if (!prefs.containsKey("اجمالي_الطلبات")) prefs.setInt("اجمالي_الطلبات", 0);

    if (!prefs.containsKey("الوقود_مفعل")) prefs.setBool("الوقود_مفعل", false);
    if (!prefs.containsKey("صافي_الربح_وقود")) prefs.setDouble("صافي_الربح_وقود", 0.0);
    if (!prefs.containsKey("تكلفة_الوقود")) prefs.setDouble("تكلفة_الوقود", 0.0);
    if (!prefs.containsKey("اللترات_المستخدمة")) prefs.setDouble("اللترات_المستخدمة", 0.0);
    if (!prefs.containsKey("المسافة_المقطوعة")) prefs.setDouble("المسافة_المقطوعة", 0.0);

    if (!prefs.containsKey("طريقة_الدفع_نوع")) prefs.setString("طريقة_الدفع_نوع", "حساب بنكي");
    if (!prefs.containsKey("طريقة_الدفع_IBAN")) prefs.setString("طريقة_الدفع_IBAN", "•••••••4567 SA");
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      // read balance according to tab
      switch (selectedTab) {
        case 0: currentBalance = prefs.getDouble("رصيد_اليوم") ?? 0.0; break;
        case 1: currentBalance = prefs.getDouble("رصيد_الأسبوع") ?? 0.0; break;
        case 2: currentBalance = prefs.getDouble("رصيد_الشهر") ?? 0.0; break;
        case 3: currentBalance = prefs.getDouble("رصيد_الكل") ?? 0.0; break;
      }

      meanOrderValue = prefs.getDouble("متوسط_قيمة_الطلب") ?? 0.0;
      pendingBalance = prefs.getDouble("قيد_التحويل") ?? 0.0;
      availableBalance = prefs.getDouble("رصيد_متاح_للسحب") ?? 0.0;
      totalOrders = prefs.getInt("اجمالي_الطلبات") ?? 0;

      paymentType = prefs.getString("طريقة_الدفع_نوع") ?? 'حساب بنكي';
      paymentIBAN = prefs.getString("طريقة_الدفع_IBAN") ?? '•••••••4567 SA';

      isFuelActive = prefs.getBool("الوقود_مفعل") ?? false;
      fuelProfit = prefs.getDouble("صافي_الربح_وقود") ?? 0.0;
      fuelCost = prefs.getDouble("تكلفة_الوقود") ?? 0.0;
      litersUsed = prefs.getDouble("اللترات_المستخدمة") ?? 0.0;
      distance = prefs.getDouble("المسافة_المقطوعة") ?? 0.0;
    });
  }

  void _onTabSelected(int idx) {
    setState(() { selectedTab = idx; });
    _loadData();
  }

  void _toggleFuelActive() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool("الوقود_مفعل", !isFuelActive);
    setState(() { isFuelActive = !isFuelActive; });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header and balance gradient
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromRGBO(5 ,150 ,105,1),
                      Color.fromRGBO(0, 137, 123,1),
                      Color.fromRGBO(0, 172, 193,1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(24),
                    bottomRight: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Text('💰', style: TextStyle(fontSize: 24)),
                              SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('الأرباح',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    )),
                                  Text('تتبع أرباحك وإحصائياتك العامة',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 12,
                                    )),
                                ],
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: (){
                              _downloadReportAsPDF();
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Icon(Icons.download, color: Colors.white, size: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('الرصيد الحالي',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.9),
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      currentBalance.toStringAsFixed(2),
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      )),
                                    SizedBox(width: 8),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Text('ر.س',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                        )),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.trending_up, color: Colors.white, size: 14),
                                      SizedBox(width: 4),
                                      Text('%15+ مقارنة بالأسبوع الماضي',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                          )),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle, color: Colors.white, size: 14),
                                      SizedBox(width: 4),
                                      Text('0 طلب',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 11,
                                          )),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    Container(
                      height: 140,
                      margin: EdgeInsets.symmetric(horizontal: 20),
                      padding: EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: _buildTab('اليوم', 0, currentBalance)),
                          Expanded(child: _buildTab('هذا الأسبوع', 1, prefsValue('رصيد_الأسبوع'))),
                          Expanded(child: _buildTab('هذا الشهر', 2, prefsValue('رصيد_الشهر'))),
                          Expanded(child: _buildTab('الكل', 3, prefsValue('رصيد_الكل'))),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
              SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard('📊', '${meanOrderValue.toStringAsFixed(2)} ر.س', 'متوسط قيمة الطلب', Colors.blue[100]!),
                        ),
                        Expanded(
                          child: _buildStatCard('⏳', '${pendingBalance.toStringAsFixed(2)}', 'قيد التحويل', Colors.orange[100]!),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard('💳', '${availableBalance.toStringAsFixed(2)}', 'رصيد متاح للسحب', Colors.green[100]!),
                        ),
                        Expanded(
                          child: _buildStatCard('📦', '$totalOrders', 'إجمالي الطلبات', Colors.purple[100]!),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('طريقة الدفع',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                )),
                              Row(
                                children: [
                                  Icon(Icons.edit, size: 16, color: Colors.orange),
                                  SizedBox(width: 4),
                                  Text('تعديل',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.orange,
                                    )),
                                ],
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[50],
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey[200]!),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(Icons.account_balance, color: Colors.blue),
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(paymentType,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                        )),
                                      SizedBox(height: 4),
                                      Text('رقم IBAN${paymentIBAN}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[600],
                                          )),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    // Fuel and download section
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.green[200]!),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.account_balance_wallet, color: Colors.green[700], size: 28),
                                  SizedBox(height: 8),
                                  Text('سحب الأرباح',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.green[700],
                                      )),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: (){
                                _downloadReportAsPDF();
                              },
                              child: Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 10,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    Icon(Icons.download, color: Colors.blue, size: 28),
                                    SizedBox(height: 8),
                                    Text('تنزيل التقرير',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87,
                                        )),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    // Fuel widget
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blue[100]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.red[100],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text('⛽', style: TextStyle(fontSize: 28)),
                                  ),
                                  const SizedBox(width: 10),
                                  Text('منتج الوقود',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black87,
                                    )),
                                ],
                              ),
                              GestureDetector(
                                onTap: _toggleFuelActive,
                                child: Container(
                                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isFuelActive ? Color.fromARGB(54, 129, 199, 132) : Colors.grey[300],
                                    borderRadius: BorderRadius.circular(12),
                                    border: isFuelActive ? Border.all(color: Colors.green) : null,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.circle,
                                          color: isFuelActive ? Colors.green : Colors.red),
                                      const SizedBox(width: 20),
                                      Text(isFuelActive ? 'مفعل' : 'غير مفعل',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isFuelActive ? Colors.green[700] : Colors.grey[700],
                                        )),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12),
                          !isFuelActive
                              ? Row(
                                  children: [
                                    SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'تتبع تكلفة الوقود يساعدك بمعرفة تكلفة الوقود...',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[700],
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : FuelStatsUI(
                                  fuelProfit: fuelProfit,
                                  fuelCost: fuelCost,
                                  litersUsed: litersUsed,
                                  distance: distance,
                                ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double prefsValue(String key) {
    // for tab balance usage
    // Note: Do not use inside build for setState (just for initial value usage in tabs)
    // call _loadData after tab change for reflect all data
    final prefs = SharedPreferences.getInstance();
    // this is synchronous mock for now -- real value is in _loadData
    // if you want live value on tab you can make build async or cache in variables
    return currentBalance;
  }

  Widget _buildTab(String title, int index, double value) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () => _onTabSelected(index),
      child: Container(
        padding: const EdgeInsets.all(20),
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          color: isSelected ? Colors.green : Colors.white,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Icon(
              Icons.calendar_month,
              color: isSelected ? Colors.white : Colors.grey[600],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[600],
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.center,
              child: Text(
                value.toStringAsFixed(2),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[600],
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String emoji, String value, String label, Color bgColor) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(emoji, style: TextStyle(fontSize: 20)),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}

// Fuel Stats Widget
class FuelStatsUI extends StatelessWidget {
  final double fuelProfit;
  final double fuelCost;
  final double litersUsed;
  final double distance;
  const FuelStatsUI({
    super.key,
    required this.fuelProfit,
    required this.fuelCost,
    required this.litersUsed,
    required this.distance,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: "صافي الربح",
                value: "${fuelProfit.toStringAsFixed(2)}",
                background: Color(0xffE9FFF2),
                valueColor: Color(0xff00A86B),
                icon: Icons.attach_money,
                iconColor: Colors.orange,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: StatCard(
                title: "تكلفة الوقود",
                value: "${fuelCost.toStringAsFixed(2)}",
                background: Color(0xffFFF4ED),
                valueColor: Color(0xffFF7A00),
                icon: Icons.local_gas_station,
                iconColor: Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: StatCard(
                title: "اللترات المستخدمة",
                value: "${litersUsed.toStringAsFixed(1)} لتر",
                background: Color(0xffF5EFFF),
                valueColor: Color(0xff6A40F0),
                icon: Icons.water_drop_outlined,
                iconColor: Color(0xff6A40F0),
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: StatCard(
                title: "المسافة المقطوعة",
                value: "${distance.toStringAsFixed(1)} كم",
                background: Color(0xffEAF3FF),
                valueColor: Color(0xff007BFF),
                icon: Icons.alt_route,
                iconColor: Color(0xff007BFF),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color background;
  final Color valueColor;
  final IconData icon;
  final Color iconColor;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.background,
    required this.valueColor,
    required this.icon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 5),
              Icon(icon, size: 18, color: iconColor),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';


// class EarningsPage extends StatefulWidget {
//   const EarningsPage({Key? key}) : super(key: key);

//   @override
//   State<EarningsPage> createState() => _EarningsPageState();
// }

// class _EarningsPageState extends State<EarningsPage> {
//   int selectedTab = 3;
//   bool isFuelActive = false;
//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: 
//                     [
//                       Color.fromRGBO(5 ,150 ,105,1),
//                       Color.fromRGBO(0, 137, 123,1),
//                       Color.fromRGBO(0, 172, 193,1),
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.only(
//                     bottomLeft: Radius.circular(24),
//                     bottomRight: Radius.circular(24),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Row(
//                             children: [
//                               Text(
//                                 '💰',
//                                 style: TextStyle(fontSize: 24),
//                               ),
//                               SizedBox(width: 8),
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     'الأرباح',
//                                     style: TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 20,
//                                       fontWeight: FontWeight.bold,
//                                     ),
//                                   ),
//                                   Text(
//                                     'تتبع أرباحك وإحصائياتك العامة',
//                                     style: TextStyle(
//                                       color: Colors.white.withOpacity(0.9),
//                                       fontSize: 12,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           Container(
//                             padding: EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 6,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(20),
//                             ),
//                             child: Row(
//                               children: [
//                                 Icon(Icons.download, color: Colors.white, size: 16),
//                                 SizedBox(width: 4),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 20),
//                       child: Container(
//                         padding: EdgeInsets.all(20),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.15),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: Column(
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Text(
//                                   'الرصيد الحالي',
//                                   style: TextStyle(
//                                     color: Colors.white.withOpacity(0.9),
//                                     fontSize: 14,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 8),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Row(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   children: [
//                                     Text(
//                                       '0.00',
//                                       style: TextStyle(
//                                         color: Colors.white,
//                                         fontSize: 32,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     SizedBox(width: 8),
//                                     Padding(
//                                       padding: const EdgeInsets.only(bottom: 6),
//                                       child: Text(
//                                         'ر.س',
//                                         style: TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 16,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 12),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Row(
//                                   children: [
//                                     Container(
//                                       padding: EdgeInsets.symmetric(
//                                         horizontal: 8,
//                                         vertical: 4,
//                                       ),
//                                       decoration: BoxDecoration(
//                                         color: Colors.white.withOpacity(0.2),
//                                         borderRadius: BorderRadius.circular(8),
//                                       ),
//                                       child: Row(
//                                         children: [
//                                           Icon(
//                                             Icons.trending_up,
//                                             color: Colors.white,
//                                             size: 14,
//                                           ),
//                                           SizedBox(width: 4),
//                                           Text(
//                                             '%15+ مقارنة بالأسبوع الماضي',
//                                             style: TextStyle(
//                                               color: Colors.white,
//                                               fontSize: 11,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 Container(
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 10,
//                                     vertical: 4,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: Colors.white.withOpacity(0.2),
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Row(
//                                     children: [
//                                       Icon(
//                                         Icons.check_circle,
//                                         color: Colors.white,
//                                         size: 14,
//                                       ),
//                                       SizedBox(width: 4),
//                                       Text(
//                                         '0 طلب',
//                                         style: TextStyle(
//                                           color: Colors.white,
//                                           fontSize: 11,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                     Container(
//                       height: 140,
//                       margin: EdgeInsets.symmetric(horizontal: 20),
//                       padding: EdgeInsets.all(4),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.15),
//                         borderRadius: BorderRadius.circular(30),
//                       ),
//                       child: Row(
//                         children: [
//                           Expanded(child:_buildTab('اليوم', 0, 250)),
//                           Expanded(child:_buildTab('هذا الأسبوع', 1, 250)),
//                           Expanded(child:_buildTab('هذا الشهر', 2, 250)),
//                           Expanded(child:_buildTab('الكل', 3, 250)),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 20),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 16),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         SizedBox(width: 12),
//                         Expanded(
//                           child: _buildStatCard(
//                             '📊',
//                             '0 ر.س',
//                             'متوسط قيمة الطلب',
//                             Colors.blue[100]!,
//                           ),
//                         ),
//                         Expanded(
//                           child: _buildStatCard(
//                             '⏳',
//                             '0.00',
//                             'قيد التحويل',
//                             Colors.orange[100]!,
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 12),
//                     Row(
//                       children: [
//                         SizedBox(width: 12),
//                         Expanded(
//                           child: _buildStatCard(
//                             '💳',
//                             '0.00',
//                             'رصيد متاح للسحب',
//                             Colors.green[100]!,
//                           ),
//                         ),
//                         Expanded(
//                           child: _buildStatCard(
//                             '📦',
//                             '0',
//                             'إجمالي الطلبات',
//                             Colors.purple[100]!,
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: 20),
//                     Container(
//                       padding: EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.04),
//                             blurRadius: 10,
//                             offset: Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 'طريقة الدفع',
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.black87,
//                                 ),
//                               ),
//                               Row(
//                                 children: [
//                                   Icon(Icons.edit, size: 16, color: Colors.orange),
//                                   SizedBox(width: 4),
//                                   Text(
//                                     'تعديل',
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       color: Colors.orange,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: 12),
//                           Container(
//                             padding: EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: Colors.grey[50],
//                               borderRadius: BorderRadius.circular(12),
//                               border: Border.all(color: Colors.grey[200]!),
//                             ),
//                             child: Row(
//                               children: [
//                                 Container(
//                                   padding: EdgeInsets.all(8),
//                                   decoration: BoxDecoration(
//                                     color: Colors.blue[50],
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Icon(Icons.account_balance, color: Colors.blue),
//                                 ),
//                                 SizedBox(width: 12),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         'حساب بنكي',
//                                         style: TextStyle(
//                                           fontSize: 14,
//                                           fontWeight: FontWeight.w600,
//                                           color: Colors.black87,
//                                         ),
//                                       ),
//                                       SizedBox(height: 4),
//                                       Text(
//                                         'رقم IBAN•••••••4567 SA',
//                                         style: TextStyle(
//                                           fontSize: 12,
//                                           color: Colors.grey[600],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 16),
//                     Container(
//                       padding: EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.white,
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.04),
//                             blurRadius: 10,
//                             offset: Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child: Container(
//                               padding: EdgeInsets.all(16),
//                               decoration: BoxDecoration(
//                                 color: Colors.green[50],
//                                 borderRadius: BorderRadius.circular(16),
//                                 border: Border.all(color: Colors.green[200]!),
//                               ),
//                               child: Column(
//                                 children: [
//                                   Icon(Icons.account_balance_wallet,
//                                       color: Colors.green[700], size: 28),
//                                   SizedBox(height: 8),
//                                   Text(
//                                     'سحب الأرباح',
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.green[700],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           Expanded(
//                             child: Container(
//                               padding: EdgeInsets.all(16),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(16),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: Colors.black.withOpacity(0.04),
//                                     blurRadius: 10,
//                                     offset: Offset(0, 2),
//                                   ),
//                                 ],
//                               ),
//                               child: Column(
//                                 children: [
//                                   Icon(Icons.download, color: Colors.blue, size: 28),
//                                   SizedBox(height: 8),
//                                   Text(
//                                     'تنزيل التقرير',
//                                     style: TextStyle(
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w600,
//                                       color: Colors.black87,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           SizedBox(width: 12),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 16),
//                     Container(
//                       padding: EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.blue[50],
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(color: Colors.blue[100]!),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceAround,
//                                 children: [
//                                   Container(
//                                     padding: EdgeInsets.all(12),
//                                     decoration: BoxDecoration(
//                                       color: Colors.red[100],
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     child: Text('⛽', style: TextStyle(fontSize: 28)),
//                                   ),
//                                   const SizedBox(width: 10),
//                                   Text(
//                                     'منتج الوقود',
//                                     style: TextStyle(
//                                       fontSize: 16,
//                                       fontWeight: FontWeight.bold,
//                                       color: Colors.black87,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               GestureDetector(
//                                 onTap: () {
//                                   setState(() {
//                                     isFuelActive = !isFuelActive;
//                                   });
//                                 },
//                                 child: Container(
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: 12,
//                                     vertical: 4,
//                                   ),
//                                   decoration: BoxDecoration(
//                                     color: isFuelActive? const Color.fromARGB(54, 129, 199, 132):Colors.grey[300],
//                                     borderRadius: BorderRadius.circular(12),
//                                     border:isFuelActive? BoxBorder.all(
//                                       color: Colors.green
//                                     ):null,
//                                   ),
//                                   child: Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       Icon(
//                                         Icons.circle,
//                                         color: isFuelActive? Colors.green:Colors.red,
//                                       ),
//                                       const SizedBox(width: 20,),
//                                       Text(
//                                         isFuelActive? 'مفعل':'غير مفعل',
//                                         style: TextStyle(
//                                           fontSize: 11,
//                                           color:isFuelActive? Colors.green[700]:Colors.grey[700],
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           SizedBox(height: 12),
//                           !isFuelActive? Row(
//                             children: [
                              
//                               SizedBox(width: 12),
//                               Expanded(
//                                 child: Text(
//                                   'تتبع تكلفة الوقود يساعدك بمعرفة تكلفة الوقود...',
//                                   style: TextStyle(
//                                     fontSize: 12,
//                                     color: Colors.grey[700],
//                                     height: 1.5,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ):FuelStatsUI(),
//                         ],
//                       ),
//                     ),
//                     SizedBox(height: 24),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTab(String title, int index,double value) {
//     final isSelected = selectedTab == index;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           selectedTab = index;
//         });
//       },
//       child: Container(
//         padding: const EdgeInsets.all(20),
//         width: double.infinity,
//         height: double.infinity,
//         decoration: BoxDecoration(
//           color: isSelected ? Colors.green : const Color.fromARGB(255, 255, 255, 255),
//           borderRadius: BorderRadius.circular(26),
//         ),
//         // alignment: Alignment.center,
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.end,
//           children: [
//             Icon(
//               Icons.calendar_month,
//               color: isSelected ? Colors.white : const Color.fromARGB(255, 123, 117, 117).withOpacity(0.7),
//             ),
//             const SizedBox(height: 12,),
//             Text(
//               title,
//               style: TextStyle(
//                 color: isSelected ? Colors.white : const Color.fromARGB(255, 123, 117, 117).withOpacity(0.7),
//                 fontSize: 12,
//                 fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//               ),
//             ),
//             const SizedBox(height: 10,),
//             Align(
//               alignment:Alignment.center,
//               child: Text(
//                 value.toString(),
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   color: isSelected ? Colors.white : const Color.fromARGB(255, 123, 117, 117).withOpacity(0.7),
//                   fontSize: 15,
//                   fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildStatCard(
//       String emoji, String value, String label, Color bgColor) {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.04),
//             blurRadius: 10,
//             offset: Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Container(
//                 padding: EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: bgColor,
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 child: Text(emoji, style: TextStyle(fontSize: 20)),
//               ),
//             ],
//           ),
//           SizedBox(height: 12),
//           Text(
//             value,
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//           ),
//           SizedBox(height: 4),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 12,
//               color: Colors.grey[600],
//             ),
//           ),
//         ],
//       ),
//     );
//   }


// }

// class FuelStatsSection extends StatelessWidget {
//   const FuelStatsSection({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         const SizedBox(height: 15),

//         /// --- First Row (صافي الربح + تكلفة الوقود)
//         Row(
//           children: const [
//             Expanded(
//               child: StatCard(
//                 title: "صافي الربح",
//                 value: "0.00",
//                 icon: Icons.savings_outlined,
//                 iconColor: Colors.orange,
//                 background: Color(0xffE8FFF3),
//                 valueColor: Color(0xff00A86B),
//               ),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: StatCard(
//                 title: "تكلفة الوقود",
//                 value: "0.00",
//                 icon: Icons.local_gas_station,
//                 iconColor: Colors.red,
//                 background: Color(0xffFFF4EC),
//                 valueColor: Color(0xffFF6A00),
//               ),
//             ),
//           ],
//         ),

//         const SizedBox(height: 12),

//         /// --- Second Row (اللترات المستخدمة + المسافة المقطوعة)
//         Row(
//           children: const [
//             Expanded(
//               child: StatCard(
//                 title: "اللترات المستخدمة",
//                 value: "0.0 لتر",
//                 icon: Icons.local_drink_outlined,
//                 iconColor: Colors.deepPurple,
//                 background: Color(0xffF5EFFF),
//                 valueColor: Colors.deepPurple,
//               ),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: StatCard(
//                 title: "المسافة المقطوعة",
//                 value: "0.0 كم",
//                 icon: Icons.alt_route_outlined,
//                 iconColor: Colors.blue,
//                 background: Color(0xffEAF3FF),
//                 valueColor: Colors.blue,
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }
// class FuelStatsUI extends StatelessWidget {
//   const FuelStatsUI({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Row(
//           children: const [
//             Expanded(
//               child: StatCard(
//                 title: "صافي الربح",
//                 value: "0.00",
//                 background: Color(0xffE9FFF2),
//                 valueColor: Color(0xff00A86B),
//                 icon: Icons.attach_money,
//                 iconColor: Colors.orange,
//               ),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: StatCard(
//                 title: "تكلفة الوقود",
//                 value: "0.00",
//                 background: Color(0xffFFF4ED),
//                 valueColor: Color(0xffFF7A00),
//                 icon: Icons.local_gas_station,
//                 iconColor: Colors.red,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Row(
//           children: const [
//             Expanded(
//               child: StatCard(
//                 title: "اللترات المستخدمة",
//                 value: "0.0 لتر",
//                 background: Color(0xffF5EFFF),
//                 valueColor: Color(0xff6A40F0),
//                 icon: Icons.water_drop_outlined,
//                 iconColor: Color(0xff6A40F0),
//               ),
//             ),
//             SizedBox(width: 12),
//             Expanded(
//               child: StatCard(
//                 title: "المسافة المقطوعة",
//                 value: "0.0 كم",
//                 background: Color(0xffEAF3FF),
//                 valueColor: Color(0xff007BFF),
//                 icon: Icons.alt_route,
//                 iconColor: Color(0xff007BFF),
//               ),
//             ),
//           ],
//         ),
//       ],
//     );
//   }
// }

// class StatCard extends StatelessWidget {
//   final String title;
//   final String value;
//   final Color background;
//   final Color valueColor;
//   final IconData icon;
//   final Color iconColor;

//   const StatCard({
//     super.key,
//     required this.title,
//     required this.value,
//     required this.background,
//     required this.valueColor,
//     required this.icon,
//     required this.iconColor,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: background,
//         borderRadius: BorderRadius.circular(14),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.end,
//             children: [
//               Text(
//                 title,
//                 textDirection: TextDirection.rtl,
//                 style: const TextStyle(
//                   fontSize: 13,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(width: 5),
//               Icon(icon, size: 18, color: iconColor),
//             ],
//           ),
//           const SizedBox(height: 10),
//           Text(
//             value,
//             textDirection: TextDirection.rtl,
//             style: TextStyle(
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               color: valueColor,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
