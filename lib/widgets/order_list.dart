import 'package:flutter/material.dart';

class NoOrdersScreen extends StatelessWidget {
  const NoOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [      
          const SizedBox(height: 40),
        
          const Icon(Icons.wb_sunny_outlined,
              size: 60, color: Colors.grey),
        
          const SizedBox(height: 18),
        
          const Text(
            "ابدأ يومك لاستقبال الطلبات",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        
          const SizedBox(height: 6),
        
          const Text(
            "اضغط على زر “ابدأ يومك الآن” أعلاه",
            style: TextStyle(fontSize: 14, color: Colors.black54),
          ),
        
          const SizedBox(height: 40),
        
          // Info bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(
              "💡 بعد بدء اليوم، ستظهر جميع طلبات التوصيل المتاحة في منطقتك",
              style: TextStyle(fontSize: 15, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

}