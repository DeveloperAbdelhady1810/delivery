import 'package:flutter/material.dart';

class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الرئيسية'),
        centerTitle: true,
      ),
      body: Center(
        child: Text(
          'ضع هنا واجهة الخريطة والطلبات',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

