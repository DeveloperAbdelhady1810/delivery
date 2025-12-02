import 'package:flutter/material.dart';

class StartDayPopup extends StatelessWidget {
  const StartDayPopup({super.key, required this.onDayStarted});
  final Function onDayStarted; 
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 360,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black12.withOpacity(0.15),
              blurRadius: 18,
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Sun Icon
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE6F7EA),
              ),
              child: const Icon(Icons.wb_sunny,
                  color: Colors.green, size: 40),
            ),
  
            const SizedBox(height: 20),
  
            const Text(
              "صباح الخير!",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
  
            const SizedBox(height: 8),
  
            const Text(
              "ابدأ يومك الآن لتتمكن من استقبال طلبات التوصيل في منطقتك",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.black54),
            ),
  
            const SizedBox(height: 24),
  
            // Work Status Box
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: const Color(0xFFF3FAFF),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "حالة العمل",
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(width: 5),
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                                color: Colors.green, shape: BoxShape.circle),
                          ),
                        ],
                      ),
                      Text(
                        "جاهز للعمل",
                        style: TextStyle(
                          fontSize: 15,
                          color: Color.fromRGBO(119, 127, 142, 1)
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 4),
                  const Text(
                    "سيتم عرض الطلبات المتاحة في منطقتك بعد بدء اليوم",
                    style: TextStyle(fontSize: 13, color: Colors.black45),
                  ),
                ],
              ),
            ),
  
            const SizedBox(height: 22),
  
            // Start Day Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1EAD4B),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  onDayStarted();
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.play_arrow_outlined,
                      size: 35,
                      color: Colors.white,
                    ),
                    Text(
                      "ابدأ يومك الآن",
                      style: TextStyle(
                        fontSize: 22,
                        color: Colors.white
                      ),
                    ),
                    SizedBox(width: 8),
                  ],
                ),
              ),
            ),
  
            const SizedBox(height: 12),
  
            const Text(
              "يمكنك إنهاء يومك في أي وقت من الإعدادات",
              style: TextStyle(fontSize: 13, color: Colors.black45),
            ),
          ],
        ),
      )
    );
  }
}