// make it stateful and calcilate time to each order
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
class OrderCard extends StatefulWidget {
  const OrderCard({super.key, required this.total, required this.location, required this.description, required this.fromLat, required this.fromLong, required this.toLat, required this.toLong, required this.currentLat, required this.currentLong, required this.roadStatus, required this.onClick});
  final double total;
  final String location;
  final String description;
  final String fromLat;
  final String fromLong;
  final String toLat;
  final String toLong;
  final double currentLat;
  final double currentLong;
  final String roadStatus;
  final Function(Map) onClick; 
  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  String calculatedTime = "";
  String calculatedDistance = "";
  String calculatedFromDistance = "";
  String googleAPIKey = "AIzaSyBbARcJfwTVbM0q-dl1AZZjFuYMluqCTNU";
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
      print("Order sent");
      if (timeResponse.statusCode == 200) {
        Map<String, dynamic> data = json.decode(timeResponse.body);
        
        if (data['status'] == 'OK') {
          final element = data['rows'][0]['elements'][0];
          print(element);
          if (element['status'] == 'OK') {
            String distanceText = element['distance']['text'];
            String durationText = element['duration']['text'];
            int durationSeconds = element['duration']['value'];
            setState(() {
              calculatedTime = durationText;
              calculatedDistance = distanceText;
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
  
  Future<String?> calculateTime2(String fromLat,String fromLong,String toLat,String toLong) async {

    final String url = "https://maps.googleapis.com/maps/api/distancematrix/json"
        "?origins=$fromLat,$fromLong"
        "&destinations=$toLat,$toLong"
        "&key=$googleAPIKey";

    try {
      http.Response timeResponse = await http.get(Uri.parse(url));
      
      // print("Request URL: $url");
      // print("Response status: ${timeResponse.statusCode}");
      // print("Response body: ${timeResponse.body}");
      print("Order sent");
      if (timeResponse.statusCode == 200) {
        Map<String, dynamic> data = json.decode(timeResponse.body);
        
        if (data['status'] == 'OK') {
          final element = data['rows'][0]['elements'][0];
          print(element);
          if (element['status'] == 'OK') {
            String distanceText = element['distance']['text'];
            String durationText = element['duration']['text'];
            int durationSeconds = element['duration']['value'];
            setState(() {
              // calculatedTime = durationText;
              calculatedFromDistance = distanceText;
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
  
  async()async{
    calculateTime(
      widget.fromLat,
      widget.fromLong,
      widget.toLat,
      widget.toLong,
    );
    calculateTime2(
      widget.currentLat.toString(),
      widget.currentLong.toString(),
      widget.fromLat,
      widget.fromLong,
    );
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    async();
  }
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        widget.onClick({
          "calculatedTime":calculatedTime,
          "calculatedDistance":calculatedDistance,
          "calculatedFromDistance":calculatedFromDistance,
          
        });
      },
      child: Center(
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              children: [
                // Left: Green amount and currency icon
                Row(
                  children: [
                    Text(
                      "${widget.total.toString()} ﷼ ",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                      ),
                    ),
                    // Icon(Icons.attach_money, color: Colors.green, size: 22),
                  ],
                ),
                SizedBox(width: 18),
                // Middle: Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          CircleAvatar(
                            radius: 5,
                            backgroundColor: Colors.blue,
                          ),
                          SizedBox(width: 6),
                          Text(widget.location, style: TextStyle(fontSize: 12)),
                        ],
                      ),
                      SizedBox(height: 9),
                      Text(
                        widget.description,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.right,
                      ),
                      SizedBox(height: 8),
                      // Details row right side
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // Green text and location icon
                          Row(
                            children: [
                              Icon(Icons.location_on, color: Colors.green, size: 19),
                              SizedBox(width: 4),
                              Text(
                                calculatedFromDistance,
                                style: TextStyle(
                                  color: Colors.green,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 15),
                          // Distance icon and text
                          Row(
                            children: [
                              Icon(Icons.navigation, color: Colors.black54, size: 15),
                              SizedBox(width: 4),
                              Text(
                                calculatedDistance,
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 15),
                          // Time icon and text
                          Row(
                            children: [
                              Icon(Icons.access_time_outlined, color: Colors.black54, size: 15),
                              SizedBox(width: 4),
                              Text(
                                "~$calculatedTime",
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 15),
                          // Orange alert icon and text
                          widget.roadStatus==""?SizedBox():Row(
                            children: [
                              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 15),
                              SizedBox(width: 4),
                              Text(
                                widget.roadStatus,
                                style: TextStyle(
                                  color: Colors.orange,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
