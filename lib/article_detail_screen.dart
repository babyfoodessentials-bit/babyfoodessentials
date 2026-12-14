import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class ArticleDetailScreen extends StatelessWidget {
  final String title;
  final String content;
  final String image;

  const ArticleDetailScreen({
    Key? key,
    required this.title,
    required this.content,
    required this.image,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dr. Reham App"), // أو يمكنك وضع عنوان المقال
        backgroundColor: Colors.teal,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // الصورة الكبيرة
            Container(
              width: double.infinity,
              height: 250,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(image),
                  fit: BoxFit.cover,
                ),
              ),
              // في حالة عدم وجود الصورة، نظهر لوناً خلفياً
              child:
                  image.isEmpty ? Container(color: Colors.teal.shade100) : null,
            ),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // العنوان
                  Text(
                    title,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.teal[900]),
                  ),
                  SizedBox(height: 10),
                  Divider(thickness: 2, color: Colors.teal.shade100),
                  SizedBox(height: 20),

                  // المحتوى (النص)
                  MarkdownBody(
                    data: content,
                    // 👇👇 هنا السحر! تحديد الألوان لكل نوع عنوان 👇👇
                    styleSheet: MarkdownStyleSheet(
                      // تنسيق النص العادي
                      p: TextStyle(
                          fontSize: 18, height: 1.6, color: Colors.black87),

                      // تنسيق القوائم
                      listBullet: TextStyle(fontSize: 18, color: Colors.teal),

                      // (#) العنوان الرئيسي (تيل غامق)
                      h1: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[800],
                          height: 2 // مسافة فوق وتحت العنوان
                          ),

                      // (##) عناوين التحذير/الأسئلة (وردي غامق) - لعنوان "كيف أعرف"
                      h2: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink[700],
                          height: 2),

                      // (###) عناوين النصائح (برتقالي) - لعنوان "نصيحة د. ريهام"
                      h3: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[800], // لون مميز للنصيحة
                          fontStyle: FontStyle.italic,
                          height: 2),

                      // (####) عناوين الجداول/التنسيق (أزرق) - لعنوان "تنسيق الرضاعة"
                      h4: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[800],
                          height: 2),
                    ),

                    // دالة الصور (كما هي بدون تغيير)
                    imageBuilder: (uri, title, alt) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 15.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(15),
                          child: Image.asset(
                            uri.toString(),
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (c, o, s) => Container(
                              height: 150,
                              color: Colors.grey[200],
                              child:
                                  Icon(Icons.broken_image, color: Colors.grey),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
