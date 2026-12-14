import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'article_detail_screen.dart'; // سننشئ هذا الملف في الخطوة القادمة

class ArticlesView extends StatefulWidget {
  final bool isEnglish;
  const ArticlesView({Key? key, required this.isEnglish}) : super(key: key);

  @override
  _ArticlesViewState createState() => _ArticlesViewState();
}

class _ArticlesViewState extends State<ArticlesView> {
  List<dynamic> _articles = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadArticles();
  }

  // دالة قراءة الملف
  Future<void> loadArticles() async {
    try {
      final String response =
          await rootBundle.loadString('assets/data/articles.json');
      final data = json.decode(response);
      setState(() {
        _articles = widget.isEnglish ? data['english'] : data['arabic'];
        _isLoading = false;
      });
    } catch (e) {
      print("Error loading articles: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEnglish ? "Medical Articles" : "مقالات طبية"),
        backgroundColor: Colors.teal,
        centerTitle: true,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _articles.isEmpty
              ? Center(child: Text("No articles found"))
              : ListView.builder(
                  padding: EdgeInsets.all(16),
                  itemCount: _articles.length,
                  itemBuilder: (context, index) {
                    var article = _articles[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 16),
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      child: InkWell(
                        onTap: () {
                          // الذهاب لصفحة التفاصيل
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ArticleDetailScreen(
                                title: article['title'],
                                content: article['content'],
                                image: article['image'],
                              ),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // صورة المقال
                            ClipRRect(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12)),
                              child: Image.asset(
                                article['image'],
                                height: 150,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (c, o, s) => Container(
                                  height: 150,
                                  color: Colors.grey[300],
                                  child: Icon(Icons.image,
                                      size: 50, color: Colors.grey),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article['title'],
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.teal[800]),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    widget.isEnglish
                                        ? "Read more..."
                                        : "اقرأ المزيد...",
                                    style: TextStyle(color: Colors.teal),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
