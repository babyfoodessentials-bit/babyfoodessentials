   import 'package:flutter/material.dart';

class JourneyView extends StatelessWidget {
  final bool isEnglish;
  const JourneyView({required this.isEnglish});

  // بيانات رحلة الطعام (كاملة من الملف الأصلي)
  List<Map<String, dynamic>> getJourneyData() {
    if (isEnglish) {
      return [
        {
          'name': 'Ground Rice',
          'desc': 'Best starter grain, light & safe.',
          'details':
              'Use ground Egyptian rice and cook with water until creamy.'
        },
        {
          'name': 'Soft Oats',
          'desc': 'Prevents constipation, filling for night.',
          'details':
              'Grind oats before cooking to make them very smooth, cook with water.'
        },
        {
          'name': 'Boiled Zucchini',
          'desc': 'Very light on the stomach.',
          'details': 'Boil zucchini well and mash with the cooking water.'
        },
        {
          'name': 'Mashed Carrots',
          'desc': 'Naturally sweet and loved by babies.',
          'details': 'Carrots need longer boiling time to become soft.'
        },
        {
          'name': 'Sweet Potato',
          'desc': 'Rich in healthy carbs.',
          'details': 'Roast in the oven for better taste, then mash.'
        },
        {
          'name': 'Avocado',
          'desc': 'No cooking needed, just mash.',
          'details': 'Serve immediately after mashing to avoid browning.'
        },
        {
          'name': 'Stewed Apple',
          'desc': 'Cooked apple is very easy to digest.',
          'details': 'Peel, slightly boil, then mash (Compote).'
        },
      ];
    } else {
      return [
        {
          'name': 'أرز مطحون',
          'desc': 'مناسب للبداية، خفيف وآمن.',
          'details':
              'استخدمي أرزاً مصرياً مطحوناً واطبخيه بالماء حتى يصبح قوام كريمي.'
        },
        {
          'name': 'شوفان ناعم',
          'desc': 'يمنع الإمساك ومشبع ليلاً.',
          'details':
              'اطحني الشوفان قبل الطهي ليصبح ناعماً جداً، واطبخيه بالماء.'
        },
        {
          'name': 'كوسة مسلوقة',
          'desc': 'خفيفة جداً على المعدة.',
          'details': 'اسلقي الكوسة جيداً واهرسيها بماء السلق.'
        },
        {
          'name': 'جزر مهروس',
          'desc': 'طعم حلو ومحبب للأطفال.',
          'details': 'الجزر يحتاج وقتاً أطول في السلق ليصبح ناعماً.'
        },
        {
          'name': 'بطاطا حلوة',
          'desc': 'غنية بالكربوهيدرات الصحية.',
          'details': 'اشويها في الفرن لطعم ألذ، ثم اهرسيها.'
        },
        {
          'name': 'أفوكادو',
          'desc': 'دهون صحية وتطور المخ، لا يحتاج طهي.',
          'details': 'قدميه مباشرة بعد الهرس لتجنب تغير لونه.'
        },
        {
          'name': 'تفاح مسلوق',
          'desc': 'التفاح المطبوخ سهل الهضم جداً.',
          'details': 'قشري التفاح واسلقيه قليلاً ثم اهرسيه (الكومبوت).'
        },
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipes = getJourneyData();
    return Scaffold(
      appBar: AppBar(
        title: Text(isEnglish ? "First Food Journey" : "رحلة الطعام الأول"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: recipes.length,
        itemBuilder: (context, index) {
          final item = recipes[index];
          return Card(
            margin: EdgeInsets.only(bottom: 15),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              contentPadding: EdgeInsets.all(15),
              leading: CircleAvatar(
                backgroundColor: Colors.teal.withOpacity(0.1),
                child: Icon(Icons.restaurant, color: Colors.teal),
              ),
              title: Text(item['name'],
                  style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(item['desc']),
              trailing:
                  Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              onTap: () => _showDetails(context, item),
            ),
          );
        },
      ),
    );
  }

  void _showDetails(BuildContext context, Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(item['name'],
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal)),
            SizedBox(height: 15),
            Text(isEnglish ? "Preparation:" : ":طريقة التحضير",
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text(item['details'],
                textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            SizedBox(height: 20),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(10)),
              child: Text(
                isEnglish
                    ? "⚠️ Follow the 3-Day Rule"
                    : "⚠️ اتبعي قاعدة الـ 3 أيام",
                style: TextStyle(
                    color: Colors.orange[900], fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    );
  }
}
