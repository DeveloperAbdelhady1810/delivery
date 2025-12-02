import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:v1/widgets/order_card.dart';
import 'package:v1/widgets/order_details_screen.dart';
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});
  
  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}
List orders = [];
List transportOrders = [];
List allOrders = [];
late SharedPreferences prefs;
Map selectedOrder = {};
Map orderdata = {};
class _OrdersScreenState extends State<OrdersScreen> {
  Map roadData ={
    "paved":"مسفلت",
    "unpaved":"غير مسفلت",
    "pavedmountain":"جبلي مسفلت",
    "unpavedmountain":"جبلي غير مسفلت"
  };
  Map data = {
    'camel':{
      "name":"طلب نقل إبل",
      "image":"🐪",
    },
    'sheep':{
      "name":"طلب نقل أغنام",
      "image":"🐑"
    },
    "animals":{
      "name":"طلب نقل حيوانات أخرى",
      "image":"🐎"
    },
    "general":{
      "name":"طلب نقل أغراض عامة",
      "image":"📦"
    },
    "water":{
      "name":"طلب نقل مياة",
      "image":"💧"
    }
  };
  String googleAPIKey = "AIzaSyBbARcJfwTVbM0q-dl1AZZjFuYMluqCTNU";
  String calculatedTime = "";
  Future<String?> calculateTime(String fromLat,String fromLong,String toLat,String toLong) async {

    final String url = "https://maps.googleapis.com/maps/api/distancematrix/json"
        "?origins=$fromLat,$fromLong"
        "&destinations=$toLat,$toLong"
        "&key=$googleAPIKey";

    try {
      http.Response timeResponse = await http.get(Uri.parse(url));
      
      // print("Request URL: $url");
      // print("Response status: ${timeResponse.statusCode}");
      // print("Response body: ${timeResponse.body}");

      if (timeResponse.statusCode == 200) {
        Map<String, dynamic> data = json.decode(timeResponse.body);
        
        if (data['status'] == 'OK') {
          final element = data['rows'][0]['elements'][0];
          print(element);
          if (element['status'] == 'OK') {
            String durationText = element['duration']['text'];
            int durationSeconds = element['duration']['value'];
            setState(() {
              calculatedTime = durationText;
            });
            return durationText; // e.g., "15 mins"
            // Or return seconds: return durationSeconds.toString();
            
          } else {
            print("Element status error: ${element['status']}");
            return null;
          }
        } else {
          print("API status error: ${data['status']}");
          return null;
        }
      } else {
        print("HTTP error: ${timeResponse.statusCode}");
        return null;
      }
    } catch (e) {
      print("Exception: $e");
      return null;
    }
  }
  double calculateDistance(String fromLat,String fromLong,String toLat,String toLong) {
    // if (driver['deliveryLat'] == null || driver['deliveryLong'] == null || transportOrder['from_lat'] == null || transportOrder['from_long'] == null) {
    //   return 0.0;
    // }

    return Geolocator.distanceBetween(
          double.parse(fromLat),
          double.parse(fromLong),
          double.parse(toLat),
          double.parse(toLong),
        ) /
        1000; // Convert to kilometers
  }
  LatLng? _currentPosition;

  Future<void> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // تحقق من خدمة الموقع
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // لا تعمل الخدمة، اطلب من المستخدم تفعيلها
      return Future.error('Location services are disabled.');
    }

    // تحقق من الأذونات
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied.');
    }

    // احصل على الموقع الحالي
    final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);

    setState(() {
      _currentPosition = LatLng(position.latitude, position.longitude);
    });
  }

  async() async {
    prefs = await SharedPreferences.getInstance();

    // -------- orders ----------
    final ordersJson = prefs.getString("orders");
    List<Map<String, dynamic>> ordersFromDb = [];
    if (ordersJson != null && ordersJson.isNotEmpty) {
      final decoded = jsonDecode(ordersJson); // ممكن ترجع List أو Map حسب اللي انت حاطه
      // هنا متوقع إنك مخزن List من الأوبجكتس
      ordersFromDb = (decoded as List)
          .map((e) {
            e['state'] = "order";
            return e as Map<String, dynamic>;
          })
          // .map((e) => e as Map<String, dynamic>)
          .toList();
    }

    // -------- transportorders ----------
    final transportJson = prefs.getString("transportorders");
    List<Map<String, dynamic>> transportOrdersFromDb = [];
    if (transportJson != null && transportJson.isNotEmpty) {
      final decoded = jsonDecode(transportJson);
      transportOrdersFromDb = (decoded as List)
          .map((e) {
            e['state'] = "transportorder";
            return e as Map<String, dynamic>;
          })
          // .map((e) => e as Map<String, dynamic>)
          .toList();
    }

    await _getCurrentLocation();
    setState(() {
      allOrders.clear();
      orders.clear();
      transportOrders.clear();
      orders = ordersFromDb;
      transportOrders = transportOrdersFromDb;
      allOrders.addAll(orders);
      allOrders.addAll(transportOrders);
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
    return SingleChildScrollView(
      child: Column(
        children: [      
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(50)
                  ),
                  child: Text(
                    allOrders.length.toString(),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20
                    ),
                  ),
                ),
                Text(
                  "الطلبات المتاحة",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if(selectedOrder.isEmpty)
            _currentPosition==null?CircularProgressIndicator(color: Colors.blue,):ListView.builder(
            itemCount: orders.length + transportOrders.length,
            shrinkWrap: true,
            itemBuilder: (context, index) {
              Map order = allOrders[index];
              return OrderCard(
                onClick: (mapData){
                  setState(() {
                    selectedOrder = order;
                    orderdata=mapData;
                    orderdata['category'] = order['state']=="transportorder"?data[order['category']]['name']:"طلب تسوق";
                  });
                },
                roadStatus: order['street_status']==null?"":roadData[order['street_status']],
                total: double.tryParse(order['total'])??0.0,
                location: "",
                description: order['state']=="transportorder"?data[order['category']]['name']:"طلب تسوق",
                // fromDistance: "${calculateDistance(_currentPosition!.latitude.toString(), _currentPosition!.longitude.toString(), order['from_lat'], order['from_long'])}منك ",
                fromLat: order['from_lat'],
                fromLong: order['from_long'],
                toLat: order['to_lat'],
                toLong: order['to_long'],
                currentLat: _currentPosition!.latitude,
                currentLong: _currentPosition!.longitude,
              );
            },
          ),
          if(selectedOrder.isNotEmpty)
          OrderDetailsScreen(currentPosition: _currentPosition!,order:selectedOrder,orderdata:orderdata,onBack: (){setState(() {
            selectedOrder = {};
          });},
          onRejectOrder: (order) {
            if (order['state']=="transportorder") {
              transportOrders.remove(order);
            } else {
              orders.remove(order);
            }
            setState(() {
              selectedOrder = {};
            });
          },),
        ],
      ),
    );
  }

}