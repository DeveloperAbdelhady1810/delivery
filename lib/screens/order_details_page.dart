import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:v1/constants/app_constants.dart';
import 'package:v1/repositories/auth_repository.dart';
class OrderDetailsPage extends StatefulWidget {
  const OrderDetailsPage({super.key, required this.order, required this.orderData, required this.addressFrom, required this.addressTo, required this.lightGrey, required this.currentPosition, required this.onRejectOrder});
  final Map order;
  final Map orderData;
  final String addressFrom;
  final String addressTo;
  final Color lightGrey;
  final LatLng currentPosition;
  final Function onRejectOrder;

  @override
  State<OrderDetailsPage> createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  
  Map roadData ={
    "paved":"مسفلت",
    "unpaved":"غير مسفلت",
    "pavedmountain":"جبلي مسفلت",
    "unpavedmountain":"جبلي غير مسفلت"
  };
  TextEditingController bidController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    const blueGradient = LinearGradient(
      colors: [Color(0xFF3C4FE0), Color(0xFF6A7BFF)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    const greenButtonColor = Color(0xFF2DC653);
    const cardShadow = BoxShadow(
      color: Color(0x22000000),
      offset: Offset(0, 6),
      blurRadius: 20,
      spreadRadius: 2,
    );
    const borderRadius = BorderRadius.all(Radius.circular(18));
    const sectionSpacing = SizedBox(height: 19);
    const contentPadding = EdgeInsets.symmetric(horizontal: 16);

    return Scaffold(
      backgroundColor: Color(0xFFF5F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'تفاصيل الطلب',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            sectionSpacing,
            Padding(
              padding: contentPadding,
              child: Container(
                decoration: BoxDecoration(
                  gradient: blueGradient,
                  boxShadow: [cardShadow],
                  borderRadius: borderRadius,
                ),
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Card Title
                    Text(
                      'قم الطلب وأرسل عرضك',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 4),
                    Text(
                      'قم بتقييم المسافة والتفاصيل وأدخل السعر المناسب',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.7,
                        fontWeight: FontWeight.normal,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                    ),
                    SizedBox(height: 10),
                    // Badge and Specs Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Right: Badge block (rtl)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Color(0xFF446BF8),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 5, horizontal: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'المسافة',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    widget.orderData['calculatedDistance'],
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(height: 7),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.do_not_disturb_on,
                                          color: Colors.grey[300], size: 19),
                                      SizedBox(width: 4),
                                      Text(
                                        'حالة الطريق: ${widget.order['street_status']==null?"غير محدد":roadData[widget.order['street_status']]}',
                                        style: TextStyle(
                                          color: Colors.grey[100],
                                          fontSize: 11.5,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Spacer(),
                      ],
                    ),
                    SizedBox(height: 18),
                    // Price Input area
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(13),
                        boxShadow: [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 13,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 13, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: bidController,
                              textAlign: TextAlign.right,
                              decoration: InputDecoration(
                                hintText: 'أدخل السعر الذي…',
                                hintStyle: TextStyle(
                                  fontWeight: FontWeight.normal,
                                  color: Colors.grey[400],
                                  fontSize: 13.8,
                                ),
                                border: InputBorder.none,
                              ),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          SizedBox(width: 9),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(7),
                            child: Material(
                              color: greenButtonColor,
                              child: InkWell(
                                onTap: () async {
                                  http.Response response = await http.post(
                                    Uri.parse(
                                      "${AppConstants.baseApiUrl}/bid-on-transport-order"
                                    ),
                                    body: {
                                      "delivery_id":(await AuthRepository().getCurrentUser())!.id.toString(),
                                      "user_id":widget.order['user_id'].toString(),
                                      "transport_order_id":widget.order['id'].toString(),
                                      "before":widget.order['total'].toString(),
                                      "after":bidController.text,
                                      "bidder":"delivery",
                                      "time":widget.orderData['calculatedTime'],
                                      "deliveryLong": widget.currentPosition.longitude.toString(),
                                      "deliveryLat": widget.currentPosition.latitude.toString()
                                    }

                                  );
                                  if (json.decode(response.body)['success']==true) {
                                    print(response.body);
                                    Fluttertoast.showToast(
                                      msg: "تم تقديم عرضك بنجاح",
                                      toastLength: Toast.LENGTH_LONG,
                                      gravity: ToastGravity.TOP_RIGHT,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor: Colors.green,
                                      textColor: Colors.white,
                                      fontSize: 16.0,
                                    );
                                    setState(() {
                                      bidController.clear();
                                    });
                                  }else{
                                    Fluttertoast.showToast(
                                      msg: "حدث خطأ اثناء تقديم العرض",
                                      toastLength: Toast.LENGTH_LONG,
                                      gravity: ToastGravity.TOP_RIGHT,
                                      timeInSecForIosWeb: 1,
                                      backgroundColor: Colors.red,
                                      textColor: Colors.white,
                                      fontSize: 16.0,
                                    );
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 15, vertical: 10.6),
                                  child: Row(
                                    children: [
                                      Text(
                                        'إرسال',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13.2,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(Icons.arrow_forward,
                                          color: Colors.white, size: 18.8),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.7),
                    Text(
                      'سيتم إرسال عرضك للسائق عبر واتساب و SMS فوراً',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 11.5,
                        fontWeight: FontWeight.normal,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            sectionSpacing,

            // Sensitive Information Section
            Padding(
              padding: contentPadding,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(15, 13, 15, 11),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: borderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 13,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.shield, color: Color(0xFFFFC045), size: 20),
                        SizedBox(width: 6),
                        Text(
                          'معلومات العميل حسّاسة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.grey[800],
                          ),
                          textAlign: TextAlign.right,
                        ),
                      ],
                    ),
                    SizedBox(height: 3.5),
                    Text(
                      'لحماية خصوصية العميل، تظهر معلومات الاتصال الخاصة به فقط بعد قبولك للرحلة',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12.5,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
              ),
            ),
            sectionSpacing,

            // // Order Details Section
            // Padding(
            //   padding: contentPadding,
            //   child: Container(
            //     padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
            //     width: double.infinity,
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: borderRadius,
            //       boxShadow: [
            //         BoxShadow(
            //           color: Color(0x12000000),
            //           blurRadius: 13,
            //           offset: Offset(0, 6),
            //         ),
            //       ],
            //     ),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.end,
            //       children: [
            //         Text(
            //           'تفاصيل الطلب',
            //           style: TextStyle(
            //             fontWeight: FontWeight.bold,
            //             fontSize: 14.7,
            //             color: Colors.grey[800],
            //           ),
            //           textAlign: TextAlign.right,
            //         ),
            //         SizedBox(height: 10),
            //         // Rounded bordered container for order type
            //         Container(
            //           decoration: BoxDecoration(
            //             border: Border.all(
            //                 color: Color(0xFFCCE1FF), width: 2.1),
            //             borderRadius: BorderRadius.circular(16),
            //             color: Color(0xFFF5FAFF),
            //           ),
            //           padding: const EdgeInsets.fromLTRB(11, 9, 11, 9),
            //           child: Row(
            //             mainAxisAlignment: MainAxisAlignment.end,
            //             children: [
            //               Text(
            //                 'نقل 5 خرفان',
            //                 style: TextStyle(
            //                   fontWeight: FontWeight.bold,
            //                   fontSize: 16.3,
            //                   color: Color(0xFF12508A),
            //                 ),
            //                 textAlign: TextAlign.right,
            //               ),
            //               Spacer(),
            //               Text(
            //                 'نوع الطلب:',
            //                 style: TextStyle(
            //                   fontWeight: FontWeight.normal,
            //                   fontSize: 14.1,
            //                   color: Colors.grey[700],
            //                 ),
            //                 textAlign: TextAlign.right,
            //               ),
            //             ],
            //           ),
            //         ),
            //         SizedBox(height: 13),
            //         // Key-value details
            //         infoRow('AnimalType', 'خرفان'),
            //         infoRow('Count', '5'),
            //         infoRow('Notes', 'يرجى التعامل بحذر مع الحيوانات'),
            //       ],
            //     ),
            //   ),
            // ),
            
            sectionSpacing,

            // Trip info section
            // Padding(
            //   padding: contentPadding,
            //   child: Container(
            //     width: double.infinity,
            //     padding: const EdgeInsets.fromLTRB(15, 13, 15, 12),
            //     decoration: BoxDecoration(
            //       color: Colors.white,
            //       borderRadius: borderRadius,
            //       boxShadow: [
            //         BoxShadow(
            //           color: Color(0x12000000),
            //           blurRadius: 13,
            //           offset: Offset(0, 6),
            //         ),
            //       ],
            //     ),
            //     child: Column(
            //       crossAxisAlignment: CrossAxisAlignment.end,
            //       children: [
            //         Text(
            //           'معلومات الرحلة',
            //           style: TextStyle(
            //             fontWeight: FontWeight.bold,
            //             fontSize: 14.7,
            //             color: Colors.grey[800],
            //           ),
            //           textAlign: TextAlign.right,
            //         ),
            //         SizedBox(height: 11),
            //         tripInfoRow(
            //             icon: Icons.navigation,
            //             title: 'مزرعة الخالدية، الرياض',
            //             subtitle: 'مكان الاستلام',
            //             iconColor: Color(0xFF6A7BFF)),
            //         tripInfoRow(
            //             icon: Icons.flag,
            //             title: 'حي الروابي، الرياض',
            //             subtitle: 'مكان التوصيل',
            //             iconColor: Color(0xFF23C27A)),
            //         SizedBox(height: 7),
            //         // Small info inline
            //         Row(
            //           mainAxisAlignment: MainAxisAlignment.end,
            //           children: [
            //             Icon(Icons.route, color: Color(0xFF6A7BFF), size: 18),
            //             SizedBox(width: 2),
            //             Text(
            //               '25 كم',
            //               style: TextStyle(
            //                   fontSize: 13.2,
            //                   color: Color(0xFF12508A),
            //                   fontWeight: FontWeight.w600),
            //             ),
            //             SizedBox(width: 13),
            //             Icon(Icons.warning, color: Colors.orange, size: 17),
            //             SizedBox(width: 2),
            //             Text(
            //               'طريق غير معبد',
            //               style: TextStyle(
            //                   fontSize: 12.5, color: Colors.orange[700]),
            //             ),
            //           ],
            //         ),
            //       ],
            //     ),
            //   ),
            // ),
            
            Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'تفاصيل الرحلة',
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
                SizedBox(height: 10),
                // الاستلام من
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Text section
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'الاستلام من',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.right,
                          ),
                          SizedBox(height: 2),
                          Text(
                            widget.addressFrom,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.right,
                          ),
                          SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              widget.order['street_status']==null?SizedBox():Icon(Icons.warning_amber_rounded,
                                  color: Colors.orange, size: 16),
                              widget.order['street_status']==null?SizedBox():SizedBox(width: 2),
                              widget.order['street_status']==null?SizedBox():Text(
                                widget.order['street_status'],
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.right,
                              ),
                              SizedBox(width: 7),
                              Icon(Icons.route,
                                  color: Colors.green, size: 16),
                              SizedBox(width: 2),
                              Text(
                                '${widget.orderData['calculatedDistance']}',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    Icon(Icons.location_on, color: Colors.blueGrey, size: 32),
                  ],
                ),
                SizedBox(height: 11),
                // التوصيل إلى
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'التوصيل إلى',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.right,
                          ),
                          SizedBox(height: 2),
                          Text(
                            widget.addressTo,
                            style: TextStyle(
                              color: Colors.grey[700],
                              fontSize: 13,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    Icon(Icons.location_on, color: Colors.green, size: 32),
                  ],
                ),
              ],
            ),
          ),

          // Order type box
          Container(
            width: double.infinity,
            color: widget.lightGrey,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
            margin: const EdgeInsets.symmetric(vertical: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'نوع الطلب',
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  widget.orderData['category'],
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
            sectionSpacing,

            // Status info bar
            Padding(
              padding: contentPadding,
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Color(0xFFEAF3FF),
                  borderRadius: BorderRadius.circular(9),
                ),
                padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'لم ترسل عرضاً بعد',
                      style: TextStyle(
                        color: Color(0xFF12508A),
                        fontWeight: FontWeight.bold,
                        fontSize: 14.1,
                      ),
                      textAlign: TextAlign.right,
                    ),
                    SizedBox(height: 2),
                    Text(
                      'تم تقديم تفاصيل الطلب وإرسال عرض السعر للسائق ما لم ترده',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontWeight: FontWeight.normal,
                        fontSize: 12.3,
                      ),
                      textAlign: TextAlign.right,
                    )
                  ],
                ),
              ),
            ),
            sectionSpacing,

            // Reject order button
            Padding(
              padding: contentPadding,
              child: SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onRejectOrder(widget.order);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFD80000),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'رفض الطلب',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16.3,
                        ),
                      ),
                      SizedBox(width: 7),
                      Icon(Icons.close, color: Colors.white, size: 20),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 14),
          ],
        ),
      ),
    );
  }

  // Key-Value info row
  Widget infoRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.3,
                color: Colors.black,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(width: 4),
          Container(
            width: 77,
            child: Text(
              key,
              style: TextStyle(
                fontSize: 13.3,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.left,
            ),
          ),
        ],
      ),
    );
  }

  // Trip info row with icon/title/subtext
  Widget tripInfoRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.9,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  textAlign: TextAlign.right,
                ),
                SizedBox(height: 1),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.2,
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.right,
                ),
              ],
            ),
          ),
          SizedBox(width: 7),
          Container(
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(7),
            ),
            padding: const EdgeInsets.all(7),
            child: Icon(
              icon,
              color: iconColor,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }
}
