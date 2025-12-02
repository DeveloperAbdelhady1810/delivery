import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xffF5F6FA),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: const Color(0xff0A8F5A),
          title: const Text(
            "المساعدة والدعم",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,color: Colors.white),
          ),
          centerTitle: false,
          actions: const [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.arrow_forward_ios, color: Colors.white),
            ),
          ],
        ),

        body: SingleChildScrollView(
          child: Column(
            children: [

              // =========================================================
              // حالة طوارئ Section
              // =========================================================
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xffFF4C4C),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "حالة طوارئ؟",
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "اتصل فوراً على رقم الدعم",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            "9804 953 100 20+",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Icon(Icons.phone, color: Colors.green, size: 26),
                        ],
                      ),
                    )
                  ],
                ),
              ),

              // =========================================================
              // تواصل معنا
              // =========================================================
              SectionTitle("تواصل معنا"),

              buildContactRow(Icons.phone, "اتصل بنا", "9804 953 100 20+", "متاح 24/7"),
              buildContactRow(Icons.message, "واتساب", "9804 953 100 20+", "رد فوري"),
              buildContactRow(Icons.email, "البريد الإلكتروني", "support@sahlaat.sa", "يُرد خلال 24 ساعة"),

              const SizedBox(height: 20),

              // =========================================================
              // روابط مهمة
              // =========================================================
              Row(
                children: [
                  Expanded(child: buildMiniBox(Icons.rule, "سياسة الاستخدام")),
                  Expanded(child: buildMiniBox(Icons.menu_book, "دليل السائق")),
                  Expanded(child: buildMiniBox(Icons.video_collection, "فيديوهات تعريفية")),
                ],
              ),

              const SizedBox(height: 20),

              // =========================================================
              // الأسئلة الشائعة
              // =========================================================
              searchBar(),

              faqSection(
                title: "الطلبات والتوصيل 🚗",
                items: [
                  "كيف أقبل طلب جديد؟",
                  "ماذا لو تأخرت في التوصيل؟",
                  "كيف أرفض طلب؟",
                  "هل يمكنني إلغاء طلب بعد قبوله؟",
                ],
              ),

              faqSection(
                title: "الأسعار والأرباح 💰",
                items: [
                  "كيف أقترح سعر مختلف؟",
                  "متى أستلم أرباحي؟",
                  "هل يمكنني تغيير السعر بعد القبول؟",
                  "ما هي عمولة المنصة؟",
                ],
              ),

              faqSection(
                title: "المشاكل التقنية ⚙",
                items: [
                  "التطبيق لا يعمل بشكل صحيح",
                  "لا أستطيع تفعيل الموقع",
                  "الإشعارات لا تصل",
                  "مشكلة في التسجيل",
                ],
              ),

              faqSection(
                title: "السياسات والقواعد 📜",
                items: [
                  "ما هي معايير التقييم؟",
                  "ماذا يحدث عند انخفاض التقييم؟",
                  "هل يمكنني العمل بدوام جزئي؟",
                  "ما هي المناطق المفضلة؟",
                ],
              ),

              const SizedBox(height: 20),

              // =========================================================
              // لم تجد ما تبحث عنه
              // =========================================================
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.chat_bubble_outline,
                        size: 40, color: Colors.purple),
                    const SizedBox(height: 10),
                    const Text(
                      "لم تجد ما تبحث عنه؟",
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "فريق الدعم جاهز دائماً للمساعدة",
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 40, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {},
                      child: const Text(
                        "تواصل مع الدعم",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Widgets
  // -------------------------------------------------------------------------

  Widget SectionTitle(String title) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Text(title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
    );
  }

  Widget buildContactRow(
      IconData icon, String title, String subtitle, String status) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.green, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
                Text(subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 13)),
                Text(status,
                    style: const TextStyle(color: Colors.deepPurple, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMiniBox(IconData icon, String title) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: Colors.blue),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }

  Widget searchBar() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: TextField(
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText: "ابحث عن إجابة...",
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget faqSection({required String title, required List<String> items}) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...items.map(
            (q) => Column(
              children: [
                ListTile(
                  dense: true,
                  title: Text(q, style: const TextStyle(fontSize: 14)),
                  trailing: const Icon(Icons.help_outline),
                ),
                const Divider(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}