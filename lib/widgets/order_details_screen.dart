import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:v1/screens/order_details_page.dart';
import 'package:geocoding/geocoding.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.order, required this.orderdata, required this.onBack, required this.onRejectOrder, required this.currentPosition});
  final Map order;
  final Map orderdata;
  final Function onBack;
  final Function(Map) onRejectOrder;
  final LatLng currentPosition;
  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}
class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  String addressFrom = "";
  String addressTo = "";
  Future<String> getAddressFromLatLng(double lat, double lng) async {
    List<Placemark> placemarks = await placemarkFromCoordinates(lat, lng);

    if (placemarks.isNotEmpty) {
      Placemark place = placemarks.first;
      // print("${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}");
      // For a full address line
      String address = [
        place.street,
        place.subLocality,
        place.locality,
        place.subAdministrativeArea,
        place.administrativeArea,
        place.country,
      ].where((e) => e != null && e.isNotEmpty).join(', ');
      // print(address);
      return address;
    }
    return "مكان غير مسجل";
  }
  async()async{
    addressFrom = await getAddressFromLatLng(double.parse(widget.order['from_lat']),double.parse(widget.order['from_long']));
    addressTo = await getAddressFromLatLng(double.parse(widget.order['to_lat']),double.parse(widget.order['to_long']));
    setState(() {
      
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
    // Main color definitions
    const greenGradient = LinearGradient(
      colors: [Color(0xFF15C382), Color(0xFF1AA358)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    const blueButtonColor = Color(0xFF0066FF);
    const redButtonColor = Color(0xFFD80000);
    const lightGrey = Color(0xFFF5F5F5);
    const lightBlue = Color(0xFFF3FAFF);
    const greyBar = Color(0xFFEEEEEE);

    return SingleChildScrollView(
      child: Column(
        children: [
          // Top green gradient header
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(onPressed: (){
                widget.onBack();
              }, icon: Icon(
                Icons.close,
                color: redButtonColor,
              ))
            ],
          ),
          Container(
            width: double.infinity,
            // height: 90,
            decoration: BoxDecoration(gradient: greenGradient),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left group

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'المسافة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '${widget.orderdata['calculatedDistance']} منك',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                // Right group
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'قيمة الطلب',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '${widget.order['total']} ﷼',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '${widget.orderdata['calculatedTime']}',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Trip details section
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
                            addressFrom,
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
                                '${widget.orderdata['calculatedDistance']} كم',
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
                            addressTo,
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
            color: lightGrey,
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
                  widget.orderdata['category'],
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          // Warning message
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            child: Center(
              child: widget.order['total']=="0"
              ?
              Column(
                children: [
                  Text(
                    'يجب إدخال السعر المقترح أولاً',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 2),
                  Text(
                    'اضغط على عرض التفاصيل والتفاوض لإدخال السعر',
                    style: TextStyle(
                      color: Colors.grey[800],
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              )
              :const SizedBox() 
            ),
          ),

          // Buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
            child: Column(
              children: [
                widget.order['total']!="0"?SizedBox(
                  width: double.infinity,
                  height: 51,
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      elevation: 0,
                      shape: RoundedRectangleBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'قبول',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(Icons.check, color: Colors.white),
                      ],
                    ),
                  ),
                ):SizedBox(),
                
                widget.order['total']!="0"?SizedBox(height: 7):SizedBox(),
                SizedBox(
                  width: double.infinity,
                  height: 51,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context)=>OrderDetailsPage(currentPosition: widget.currentPosition, order:widget.order,orderData:widget.orderdata,addressFrom: addressFrom,addressTo: addressTo,lightGrey:lightGrey,onRejectOrder: (){
                        Navigator.pop(context);
                        widget.onRejectOrder(widget.order);
                      },)));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: blueButtonColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'عرض التفاصيل والتفاوض',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 7),
                        Icon(Icons.info, color: Colors.white),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 7),
                SizedBox(
                  width: double.infinity,
                  height: 51,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onRejectOrder(widget.order);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: redButtonColor,
                      elevation: 0,
                      shape: RoundedRectangleBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'رفض الطلب',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.close, color: Colors.white),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
