import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  String selectedFilter = 'يومي';
  Map<String, dynamic> data = {};

  // الكيزات لإحصائيات كل فلتر
  static const dailyKey = 'احصائيات_يومي';
  static const weeklyKey = 'احصائيات_اسبوعي';
  static const monthlyKey = 'احصائيات_شهري';

  @override
  void initState() {
    super.initState();
    _initDefaultsIfNeeded().then((_) => _loadStats());
  }

  Future<void> _initDefaultsIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    // جميع القيم تبدأ بـ 0
    if (!prefs.containsKey(dailyKey)) {
      await prefs.setString(dailyKey, json.encode({
        'rating': 0.0,
        'totalEarnings': 0,
        'todayOrders': 0,
        'completedOrders': 0,
        'totalOrders': 0,
        'canceledOrders': 0,
        'pendingOrders': 0,
        'ratingScore': 0.0,
        'cancelRate': 0.0,
        'acceptRate': 0.0,
        'completedPercent': 0,
        'pendingPercent': 0,
        'canceledPercent': 0,
      }));
    }
    if (!prefs.containsKey(weeklyKey)) {
      await prefs.setString(weeklyKey, json.encode({
        'rating': 0.0,
        'totalEarnings': 0,
        'todayOrders': 0,
        'completedOrders': 0,
        'totalOrders': 0,
        'canceledOrders': 0,
        'pendingOrders': 0,
        'ratingScore': 0.0,
        'cancelRate': 0.0,
        'acceptRate': 0.0,
        'completedPercent': 0,
        'pendingPercent': 0,
        'canceledPercent': 0,
      }));
    }
    if (!prefs.containsKey(monthlyKey)) {
      await prefs.setString(monthlyKey, json.encode({
        'rating': 0.0,
        'totalEarnings': 0,
        'todayOrders': 0,
        'completedOrders': 0,
        'totalOrders': 0,
        'canceledOrders': 0,
        'pendingOrders': 0,
        'ratingScore': 0.0,
        'cancelRate': 0.0,
        'acceptRate': 0.0,
        'completedPercent': 0,
        'pendingPercent': 0,
        'canceledPercent': 0,
      }));
    }
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    String key = selectedFilter == 'يومي'
        ? dailyKey
        : selectedFilter == 'أسبوعي'
            ? weeklyKey
            : monthlyKey;

    final jsonString = prefs.getString(key);
    if (jsonString != null) {
      setState(() => data = json.decode(jsonString));
    }
  }

  void _onFilterChanged(String val) {
    setState(() {
      selectedFilter = val;
    });
    _loadStats();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // الفلاتر
              // Row(
              //   children: [
              //     _buildFilterTab('يومي'),
              //     _buildFilterTab('أسبوعي'),
              //     _buildFilterTab('شهري'),
              //   ],
              // ),
              data.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(30),
                      child: CircularProgressIndicator(),
                    )
                  : Column(
                      children: [
                        // الهيدر العلوي
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF8E2DE2), Color(0xFFDA22FF)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text('📊',
                                              style: TextStyle(fontSize: 24)),
                                          SizedBox(width: 8),
                                          Text('الإحصائيات',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                              )),
                                        ],
                                      ),
                                      SizedBox(height: 4),
                                      Text('تتبع أداءك ومؤشرات نجاحك',
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.9),
                                            fontSize: 13,
                                          )),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Icon(Icons.notifications_outlined,
                                          color: Colors.white, size: 24),
                                      SizedBox(width: 12),
                                      Icon(Icons.settings_outlined,
                                          color: Colors.white, size: 24),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              // Top Summary Cards
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildTopCard(
                                        '⭐',
                                        'التقييم',
                                        '${data['rating'] ?? 0}',
                                        Colors.yellow[100]!),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: _buildTopCard(
                                        '👑',
                                        'إجمالي الأرباح',
                                        '${data['totalEarnings'] ?? 0}',
                                        Colors.orange[100]!),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: _buildTopCard(
                                        '📋',
                                        'طلبات اليوم',
                                        '${data['todayOrders'] ?? 0}',
                                        Colors.blue[100]!),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        // Order Status Grid
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: GridView.count(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.4,
                            children: [
                              _buildStatusCard(
                                  '✅',
                                  'طلبات مكتملة',
                                  data['completedOrders'] ?? 0,
                                  '${data['completedPercent'] ?? 0}%',
                                  Colors.green[50]!),
                              _buildStatusCard(
                                  '🔔',
                                  'إجمالي الطلبات',
                                  data['totalOrders'] ?? 0,
                                  '100%',
                                  Colors.orange[50]!),
                              _buildStatusCard(
                                  '❌',
                                  'طلبات ملغاة',
                                  data['canceledOrders'] ?? 0,
                                  '${data['canceledPercent'] ?? 0}%',
                                  Colors.red[50]!),
                              _buildStatusCard(
                                  '⏳',
                                  'طلبات قيد الانتظار',
                                  data['pendingOrders'] ?? 0,
                                  '${data['pendingPercent'] ?? 0}%',
                                  Colors.blue[50]!),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),
                        // Performance Indicators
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
                                Row(
                                  children: [
                                    Text('📈',
                                        style: TextStyle(fontSize: 20)),
                                    SizedBox(width: 8),
                                    Text('مؤشرات الأداء',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        )),
                                  ],
                                ),
                                SizedBox(height: 20),
                                _buildPerformanceItem('⭐', 'التقييم',
                                    data['ratingScore']?.toDouble() ?? 0.0, 5.0, Colors.yellow),
                                SizedBox(height: 16),
                                _buildPerformanceItem('📊', 'معدل الإلغاء',
                                    data['cancelRate']?.toDouble() ?? 0.0, 100.0, Colors.red),
                                SizedBox(height: 16),
                                _buildPerformanceItem('✅', 'معدل القبول',
                                    data['acceptRate']?.toDouble() ?? 0.0, 100.0, Colors.green),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        // Orders Distribution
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
                                Row(
                                  children: [
                                    Text('📊',
                                        style: TextStyle(fontSize: 20)),
                                    SizedBox(width: 8),
                                    Text('توزيع الطلبات',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        )),
                                  ],
                                ),
                                SizedBox(height: 20),
                                // توزيع الطلبات
                                Container(
                                  height: 30,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Row(
                                    children: [
                                      if ((data['completedPercent'] ?? 0) > 0)
                                        Expanded(
                                          flex: data['completedPercent'] ?? 0,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.green,
                                              borderRadius: BorderRadius.horizontal(
                                                  right: Radius.circular(15)),
                                            ),
                                          ),
                                        ),
                                      if ((data['pendingPercent'] ?? 0) > 0)
                                        Expanded(
                                          flex: data['pendingPercent'] ?? 0,
                                          child: Container(
                                            color: Colors.orange,
                                          ),
                                        ),
                                      if ((data['canceledPercent'] ?? 0) > 0)
                                        Expanded(
                                          flex: data['canceledPercent'] ?? 0,
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color: Colors.red,
                                              borderRadius: BorderRadius.horizontal(
                                                  left: Radius.circular(15)),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                SizedBox(height: 20),
                                _buildDistributionItem('✅', 'مكتملة',
                                    data['completedPercent'] ?? 0, Colors.green),
                                SizedBox(height: 12),
                                _buildDistributionItem('⏳', 'قيد الانتظار',
                                    data['pendingPercent'] ?? 0, Colors.orange),
                                SizedBox(height: 12),
                                _buildDistributionItem('❌', 'ملغاة',
                                    data['canceledPercent'] ?? 0, Colors.red),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        // Driver badge
                    //     Padding(
                    //       padding: const EdgeInsets.symmetric(horizontal: 16),
                    //       child: Container(
                    //         padding: EdgeInsets.all(24),
                    //         decoration: BoxDecoration(
                    //           gradient: LinearGradient(
                    //             colors: [Color(0xFFFFD700), Color(0xFFFFE55C)],
                    //             begin: Alignment.topLeft,
                    //             end: Alignment.bottomRight,
                    //           ),
                    //           borderRadius: BorderRadius.circular(16),
                    //           boxShadow: [
                    //             BoxShadow(
                    //               color: Colors.orange.withOpacity(0.3),
                    //               blurRadius: 15,
                    //               offset: Offset(0, 4),
                    //             ),
                    //           ],
                    //         ),
                    //         child: Column(
                    //           children: [
                    //             Text('🏆', style: TextStyle(fontSize: 48)),
                    //             SizedBox(height: 12),
                    //             Text('سائق مميز',
                    //                 style: TextStyle(
                    //                   fontSize: 20,
                    //                   fontWeight: FontWeight.bold,
                    //                   color: Colors.brown[800],
                    //                 )),
                    //             SizedBox(height: 8),
                    //             Text('أنت ضمن أفضل 10% من السائقين هذا الشهر!',
                    //                 textAlign: TextAlign.center,
                    //                 style: TextStyle(
                    //                   fontSize: 13,
                    //                   color: Colors.brown[700],
                    //                 )),
                    //           ],
                    //         ),
                    //       ),
                    //     ),
                    //     SizedBox(height: 24),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTab(String text) {
    final isSelected = selectedFilter == text;
    return Expanded(
      child: GestureDetector(
        onTap: () => _onFilterChanged(text),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.purple.withOpacity(0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: TextStyle(
              color: Colors.purple,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopCard(String emoji, String title, String value, Color bgColor) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(emoji, style: TextStyle(fontSize: 28)),
          SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              )),
          SizedBox(height: 4),
          Text(title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 11,
              )),
        ],
      ),
    );
  }

  Widget _buildStatusCard(String emoji, String title, int value, String percentage, Color bgColor) {
    return InkWell(
      onTap: () {},
      child: Container(
        padding: EdgeInsets.all(16),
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
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(emoji, style: TextStyle(fontSize: 24)),
            ),
            SizedBox(height: 8),
            Text('$value',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                )),
            Text(title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                )),
            Text(percentage,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.blue[600],
                  fontWeight: FontWeight.w600,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceItem(String emoji, String title, double value, double max, Color color) {
    final percentage = max == 0 ? 0 : (value / max);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(emoji, style: TextStyle(fontSize: 20)),
                SizedBox(width: 8),
                Text(title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    )),
              ],
            ),
            Text(
              value % 1 != 0 ? '${value.toStringAsFixed(1)}' : '${value.toInt()}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: percentage.toDouble(),
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
        SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('0', style: TextStyle(fontSize: 10, color: Colors.grey[500])),
            Text('${max.toInt()}',
                style: TextStyle(fontSize: 10, color: Colors.grey[500])),
          ],
        ),
      ],
    );
  }

  Widget _buildDistributionItem(String emoji, String title, int percentage, Color color) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(emoji, style: TextStyle(fontSize: 16)),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.black87,
              )),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('$percentage%',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: color,
              )),
        ),
      ],
    );
  }
}

// import 'package:flutter/material.dart';


// class StatisticsScreen extends StatefulWidget {
//   const StatisticsScreen({Key? key}) : super(key: key);

//   @override
//   State<StatisticsScreen> createState() =>
//       _StatisticsScreenState();
// }

// class _StatisticsScreenState extends State<StatisticsScreen> {
//   String selectedFilter = 'يومي';
  
//   Map<String, dynamic> getDataForFilter() {
//     switch (selectedFilter) {
//       case 'يومي':
//         return {
//           'rating': 4.8,
//           'totalEarnings': 0,
//           'todayOrders': 3,
//           'completedOrders': 0,
//           'totalOrders': 3,
//           'canceledOrders': 0,
//           'pendingOrders': 0,
//           'ratingScore': 4.8,
//           'cancelRate': 0.0,
//           'acceptRate': 94.5,
//           'completedPercent': 0,
//           'pendingPercent': 100,
//           'canceledPercent': 0,
//         };
//       case 'أسبوعي':
//         return {
//           'rating': 4.7,
//           'totalEarnings': 250,
//           'todayOrders': 15,
//           'completedOrders': 12,
//           'totalOrders': 18,
//           'canceledOrders': 2,
//           'pendingOrders': 4,
//           'ratingScore': 4.7,
//           'cancelRate': 11.1,
//           'acceptRate': 88.9,
//           'completedPercent': 67,
//           'pendingPercent': 22,
//           'canceledPercent': 11,
//         };
//       case 'شهري':
//         return {
//           'rating': 4.9,
//           'totalEarnings': 1200,
//           'todayOrders': 75,
//           'completedOrders': 68,
//           'totalOrders': 80,
//           'canceledOrders': 5,
//           'pendingOrders': 7,
//           'ratingScore': 4.9,
//           'cancelRate': 6.25,
//           'acceptRate': 93.75,
//           'completedPercent': 85,
//           'pendingPercent': 9,
//           'canceledPercent': 6,
//         };
//       default:
//         return {};
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final data = getDataForFilter();
    
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: SafeArea(
//         child: SingleChildScrollView(
//           child: Column(
//             children: [
//               // Header
//               Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     colors: [Color(0xFF8E2DE2), Color(0xFFDA22FF)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Text(
//                                   '📊',
//                                   style: TextStyle(fontSize: 24),
//                                 ),
//                                 SizedBox(width: 8),
//                                 Text(
//                                   'الإحصائيات',
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 24,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: 4),
//                             Text(
//                               'تتبع أداءك ومؤشرات نجاحك',
//                               style: TextStyle(
//                                 color: Colors.white.withOpacity(0.9),
//                                 fontSize: 13,
//                               ),
//                             ),
//                           ],
//                         ),
//                         Row(
//                           children: [
//                             Icon(Icons.notifications_outlined, color: Colors.white, size: 24),
//                             SizedBox(width: 12),
//                             Icon(Icons.settings_outlined, color: Colors.white, size: 24),
//                           ],
//                         ),
//                       ],
//                     ),
                    
//                     SizedBox(height: 20),
                    
//                     // Top Summary Cards
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _buildTopCard('⭐', 'التقييم', '${data['rating']}', Colors.yellow[100]!),
//                         ),
//                         SizedBox(width: 12),
//                         Expanded(
//                           child: _buildTopCard('👑', 'إجمالي الأرباح', '${data['totalEarnings']}', Colors.orange[100]!),
//                         ),
//                         SizedBox(width: 12),
//                         Expanded(
//                           child: _buildTopCard('📋', 'طلبات اليوم', '${data['todayOrders']}', Colors.blue[100]!),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
              
//               SizedBox(height: 16),
              
//               // Order Status Grid
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: GridView.count(
//                   shrinkWrap: true,
//                   physics: NeverScrollableScrollPhysics(),
//                   crossAxisCount: 2,
//                   crossAxisSpacing: 12,
//                   mainAxisSpacing: 12,
//                   childAspectRatio: 1.4,
//                   children: [
//                     _buildStatusCard('✅', 'طلبات مكتملة', data['completedOrders'], '${data['completedPercent']}%', Colors.green[50]!),
//                     _buildStatusCard('🔔', 'إجمالي الطلبات', data['totalOrders'], '100%', Colors.orange[50]!),
//                     _buildStatusCard('❌', 'طلبات ملغاة', data['canceledOrders'], '${data['canceledPercent']}%', Colors.red[50]!),
//                     _buildStatusCard('⏳', 'طلبات قيد الانتظار', data['pendingOrders'], '${data['pendingPercent']}%', Colors.blue[50]!),
//                   ],
//                 ),
//               ),
              
//               SizedBox(height: 16),
              
//               // Performance Indicators
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Container(
//                   padding: EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 10,
//                         offset: Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Text(
//                             '📈',
//                             style: TextStyle(fontSize: 20),
//                           ),
//                           SizedBox(width: 8),
//                           Text(
//                             'مؤشرات الأداء',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 20),
//                       _buildPerformanceItem('⭐', 'التقييم', data['ratingScore'], 5.0, Colors.yellow),
//                       SizedBox(height: 16),
//                       _buildPerformanceItem('📊', 'معدل الإلغاء', data['cancelRate'], 100.0, Colors.red),
//                       SizedBox(height: 16),
//                       _buildPerformanceItem('✅', 'معدل القبول', data['acceptRate'], 100.0, Colors.green),
//                     ],
//                   ),
//                 ),
//               ),
              
//               SizedBox(height: 16),
              
//               // Orders Distribution
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Container(
//                   padding: EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.05),
//                         blurRadius: 10,
//                         offset: Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Text(
//                             '📊',
//                             style: TextStyle(fontSize: 20),
//                           ),
//                           SizedBox(width: 8),
//                           Text(
//                             'توزيع الطلبات',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                               color: Colors.black87,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 20),
                      
//                       // Distribution Bar
//                       Container(
//                         height: 30,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(15),
//                         ),
//                         child: Row(
//                           children: [
//                             if (data['completedPercent'] > 0)
//                               Expanded(
//                                 flex: data['completedPercent'] as int,
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: Colors.green,
//                                     borderRadius: BorderRadius.horizontal(right: Radius.circular(15)),
//                                   ),
//                                 ),
//                               ),
//                             if (data['pendingPercent'] > 0)
//                               Expanded(
//                                 flex: data['pendingPercent'] as int,
//                                 child: Container(
//                                   color: Colors.orange,
//                                 ),
//                               ),
//                             if (data['canceledPercent'] > 0)
//                               Expanded(
//                                 flex: data['canceledPercent'] as int,
//                                 child: Container(
//                                   decoration: BoxDecoration(
//                                     color: Colors.red,
//                                     borderRadius: BorderRadius.horizontal(left: Radius.circular(15)),
//                                   ),
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
                      
//                       SizedBox(height: 20),
                      
//                       _buildDistributionItem('✅', 'مكتملة', data['completedPercent'], Colors.green),
//                       SizedBox(height: 12),
//                       _buildDistributionItem('⏳', 'قيد الانتظار', data['pendingPercent'], Colors.orange),
//                       SizedBox(height: 12),
//                       _buildDistributionItem('❌', 'ملغاة', data['canceledPercent'], Colors.red),
//                     ],
//                   ),
//                 ),
//               ),
              
//               SizedBox(height: 16),
              
//               // Driver Badge
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Container(
//                   padding: EdgeInsets.all(24),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [Color(0xFFFFD700), Color(0xFFFFE55C)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.circular(16),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.orange.withOpacity(0.3),
//                         blurRadius: 15,
//                         offset: Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     children: [
//                       Text(
//                         '🏆',
//                         style: TextStyle(fontSize: 48),
//                       ),
//                       SizedBox(height: 12),
//                       Text(
//                         'سائق مميز',
//                         style: TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.brown[800],
//                         ),
//                       ),
//                       SizedBox(height: 8),
//                       Text(
//                         'أنت ضمن أفضل 10% من السائقين هذا الشهر!',
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           fontSize: 13,
//                           color: Colors.brown[700],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
              
//               SizedBox(height: 24),
//             ],
//           ),
//         )
//       ),
//     );
//   }

//   Widget _buildFilterTab(String text) {
//     final isSelected = selectedFilter == text;
//     return Expanded(
//       child: GestureDetector(
//         onTap: () {
//           setState(() {
//             selectedFilter = text;
//           });
//         },
//         child: Container(
//           padding: EdgeInsets.symmetric(vertical: 10),
//           decoration: BoxDecoration(
//             color: isSelected ? Colors.white.withOpacity(0.3) : Colors.transparent,
//             borderRadius: BorderRadius.circular(26),
//           ),
//           alignment: Alignment.center,
//           child: Text(
//             text,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 13,
//               fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTopCard(String emoji, String title, String value, Color bgColor) {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.2),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: Colors.white.withOpacity(0.3)),
//       ),
//       child: Column(
//         children: [
//           Text(emoji, style: TextStyle(fontSize: 28)),
//           SizedBox(height: 8),
//           Text(
//             value,
//             style: TextStyle(
//               color: Colors.white,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           SizedBox(height: 4),
//           Text(
//             title,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.9),
//               fontSize: 11,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStatusCard(String emoji, String title, int value, String percentage, Color bgColor) {
//     return InkWell(
//       onTap: () {},
//       child: Container(
//         padding: EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 10,
//               offset: Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Container(
//               padding: EdgeInsets.all(10),
//               decoration: BoxDecoration(
//                 color: bgColor,
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               child: Text(emoji, style: TextStyle(fontSize: 24)),
//             ),
//             SizedBox(height: 8),
//             Text(
//               '$value',
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.black87,
//               ),
//             ),
//             Text(
//               title,
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.grey[600],
//               ),
//             ),
//             Text(
//               percentage,
//               style: TextStyle(
//                 fontSize: 11,
//                 color: Colors.blue[600],
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPerformanceItem(String emoji, String title, double value, double max, Color color) {
//     final percentage = (value / max);
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Row(
//               children: [
//                 Text(emoji, style: TextStyle(fontSize: 20)),
//                 SizedBox(width: 8),
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//             Text(
//               value is double && value % 1 != 0 ? '${value.toStringAsFixed(1)}' : '${value.toInt()}',
//               style: TextStyle(
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//         SizedBox(height: 8),
//         ClipRRect(
//           borderRadius: BorderRadius.circular(10),
//           child: LinearProgressIndicator(
//             value: percentage,
//             backgroundColor: Colors.grey[200],
//             valueColor: AlwaysStoppedAnimation<Color>(color),
//             minHeight: 8,
//           ),
//         ),
//         SizedBox(height: 4),
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(
//               '0',
//               style: TextStyle(fontSize: 10, color: Colors.grey[500]),
//             ),
//             Text(
//               '${max.toInt()}',
//               style: TextStyle(fontSize: 10, color: Colors.grey[500]),
//             ),
//           ],
//         ),
//       ],
//     );
//   }

//   Widget _buildDistributionItem(String emoji, String title, int percentage, Color color) {
//     return Row(
//       children: [
//         Container(
//           padding: EdgeInsets.all(6),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: Text(emoji, style: TextStyle(fontSize: 16)),
//         ),
//         SizedBox(width: 12),
//         Expanded(
//           child: Text(
//             title,
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.black87,
//             ),
//           ),
//         ),
//         Container(
//           padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//           decoration: BoxDecoration(
//             color: color.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Text(
//             '$percentage%',
//             style: TextStyle(
//               fontSize: 12,
//               fontWeight: FontWeight.w600,
//               color: color,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
