import 'package:flutter/material.dart';
import 'package:v1/widgets/map_widget.dart';
import 'package:v1/widgets/order_list.dart';

class HomePageScreen extends StatelessWidget {
  const HomePageScreen({super.key, required this.isExpanded, required this.screenHeight, required this.onExpandButtonClicked});
  final bool isExpanded;
  final double screenHeight;
  final Function onExpandButtonClicked;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: !isExpanded?  screenHeight*0.6:screenHeight*0.4,
          child: MapScreen(
            screenheight: !isExpanded?  screenHeight*0.6:screenHeight*0.4,
          ),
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
                    onTap: () =>onExpandButtonClicked,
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
          )
        
      ],
    );
  }
}