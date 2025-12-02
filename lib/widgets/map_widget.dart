import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key, required this.screenheight}) : super(key: key);
  final double screenheight;
  // final List<dynamic> orders;
  // final List<dynamic> transportOrders;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  String googleAPIKey = "AIzaSyBbARcJfwTVbM0q-dl1AZZjFuYMluqCTNU";
  String calculatedTime = "";
  late GoogleMapController _mapController;
  Set<Marker> _markers = {};
  late SharedPreferences prefs;
  List orders = [];
  List transportOrders = [];
  // Example current location
  // final LatLng _currentPosition = LatLng(30.0444, 31.2357);
  async() async {
    prefs = await SharedPreferences.getInstance();

    // -------- orders ----------
    final ordersJson = prefs.getString("orders");
    List<Map<String, dynamic>> ordersFromDb = [];
    if (ordersJson != null && ordersJson.isNotEmpty) {
      final decoded = jsonDecode(ordersJson); // ممكن ترجع List أو Map حسب اللي انت حاطه
      // هنا متوقع إنك مخزن List من الأوبجكتس
      ordersFromDb = (decoded as List)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    }

    // -------- transportorders ----------
    final transportJson = prefs.getString("transportorders");
    List<Map<String, dynamic>> transportOrdersFromDb = [];
    if (transportJson != null && transportJson.isNotEmpty) {
      final decoded = jsonDecode(transportJson);
      transportOrdersFromDb = (decoded as List)
          .map((e) => e as Map<String, dynamic>)
          .toList();
    }

    setState(() {
      orders = ordersFromDb;
      transportOrders = transportOrdersFromDb;
    });

    await _setOrderMarkers(); // بعد ما البيانات تتحدث
  }

  // async()async{
  //   prefs = await SharedPreferences.getInstance();
  //   // if (prefs.getString("orders") != null) {
  //   // final Map<String, dynamic> data =
  //   //     jsonDecode(prefs.getString("orders")!) as Map<String, dynamic>; // الجذر

  //   // transport_orders: List<Map<String, dynamic>>
  //   final List<Map<String, dynamic>> transportOrdersFromDb =
  //       (prefs.getString("transportorders") as List)
  //           .map((e) => e as Map<String, dynamic>)
  //           .toList();

  //   // orders: List<Map<String, dynamic>>
  //   final List<Map<String, dynamic>> ordersFromDb =
  //       (prefs.getString("orders") as List)
  //           .map((e) => e as Map<String, dynamic>)
  //           .toList();
  // // }

  //   setState(() {
  //   //   orders = json.decode(prefs.getString("orders")!);
  //   //   transportOrders = json.decode(prefs.getString("transportorders")!);
  //     orders = ordersFromDb;
  //     transportOrders = transportOrdersFromDb;
  //   });
  // }
  
// داخل _MapScreenState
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

  @override
  void initState() {
    super.initState();
    _getCurrentLocation().then((_) {
      async(); // تحميل البيانات من SharedPreferences
    });
  }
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
  _setOrderMarkers() async{
    Set<Marker> markers = {
      // Current location marker
      Marker(
        markerId: MarkerId('current'),
        position: _currentPosition??LatLng(30.0444, 31.2357),
        icon: BitmapDescriptor.defaultMarker,
        infoWindow: InfoWindow(title: 'موقعك الحالي'),
      ),
    };
    // Add markers for transport orders
    for (var order in transportOrders) {
      markers.add(Marker(
        markerId: MarkerId('transport_${order['id']}'),
        position: LatLng(double.parse(order['from_lat']), double.parse(order['from_long'])),
        infoWindow: InfoWindow(title: 'طلب نقل', snippet: order['details'] ?? ''),
        // icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        icon: await BitmapDescriptor.asset(ImageConfiguration(), "assets/images/orderbox.png",width: 30)

      ));

    }

    // Add markers for standard orders
    for (var order in orders) {
      markers.add(Marker(
        markerId: MarkerId('order_${order['id']}'),
        position: LatLng(double.parse(order['from_lat']), double.parse(order['from_long'])),
        infoWindow: InfoWindow(title: 'طلب توصيل'),
        // icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        icon: await BitmapDescriptor.asset(ImageConfiguration(), "assets/images/orderbox.png",width: 30)
      ));
    }

    setState(() {
      _markers = markers;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        onMapCreated: (controller) => _mapController = controller,
        initialCameraPosition: CameraPosition(
          target: _currentPosition??LatLng(30.0444, 31.2357),
          zoom: 12,
        ),
        markers: _markers,
        myLocationEnabled: true,
      ),
    );
  }
}

// import 'package:flutter/material.dart';

// class MapScreen extends StatelessWidget {
//   const MapScreen({super.key, required this.screenheight});
//   final double screenheight;
  
//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Column(
//           children: [
//             const SizedBox(height: 40),
//             _metricsBar(),

//             // Fake Map Grid
//             Expanded(
//               child: Stack(
//                 alignment: Alignment.center,
//                 children: [
//                   Container(
//                     width: double.infinity,
//                     height: screenheight,
//                     decoration: const BoxDecoration(
//                       color: Color.fromARGB(255, 0, 128, 255),
//                       // image: DecorationImage(
//                       //   image: AssetImage("assets/grid.png"),
//                       //   fit: BoxFit.cover,
//                       // ),
              
//                     ),
//                   ),
              
//                   // Current Location
//                   Positioned(
//                     bottom: 90,
//                     child: Column(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: const BoxDecoration(
//                             shape: BoxShape.circle,
//                             color: Color(0xFF3D8BFF),
//                           ),
//                           child: const Icon(Icons.navigation,
//                               size: 32, color: Colors.white),
//                         ),
//                         const SizedBox(height: 6),
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                               horizontal: 12, vertical: 6),
//                           decoration: BoxDecoration(
//                             color: Colors.blue,
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: const Text(
//                             "موقعك الحالي",
//                             style: TextStyle(color: Colors.white),
//                           ),
//                         )
//                       ],
//                     ),
//                   ),
              
//                   _parcelDot(80, -120, Colors.blue),
//                   _parcelDot(-20, 60, Colors.blue),
//                   _parcelDot(-100, 130, Colors.orange),
//                 ],
//               ),
//             ),

//             // _bottomNav(),
//           ],
//         ),
//       );
//   }

//   Widget _parcelDot(double top, double left, Color color) {
//     return Positioned(
//       top: top,
//       left: left,
//       child: Container(
//         padding: const EdgeInsets.all(14),
//         decoration: BoxDecoration(
//           color: color,
//           shape: BoxShape.circle,
//         ),
//         child: const Icon(Icons.inventory_2, color: Colors.white, size: 22),
//       ),
//     );
//   }

//   Widget _metricsBar() {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       padding: const EdgeInsets.symmetric(vertical: 16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black12.withOpacity(0.1),
//               blurRadius: 10,
//               offset: const Offset(0, 3))
//         ],
//       ),
//       child: const Row(
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           _metric("4.8", "التقييم", Colors.orange),
//           _divider(),
//           _metric("230", "مكتملة", Colors.green),
//           _divider(),
//           _metric("3", "قريبة منك", Colors.blue),
//         ],
//       ),
//     );
//   }
// }

// class _metric extends StatelessWidget {
//   final String number;
//   final String label;
//   final Color color;

//   const _metric(this.number, this.label, this.color);

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Text(number,
//             style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
//         const SizedBox(height: 4),
//         Text(label, style: TextStyle(fontSize: 14)),
//       ],
//     );
//   }
// }

// class _divider extends StatelessWidget {
//   const _divider();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 30,
//       width: 1,
//       color: Colors.grey.shade300,
//     );
//   }
// }