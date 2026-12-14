import 'package:flutter/material.dart';
import 'recipes_data.dart'; // استدعاء البيانات من الملف الذي أنشأته
import 'data/weekly_plan_screen.dart'; // استدعاء شاشة الجدول التفصيلي

class MealPlansView extends StatelessWidget {
  final bool isEnglish;
  const MealPlansView({required this.isEnglish});

  @override
  Widget build(BuildContext context) {
    // جلب خطط الوجبات من ملف البيانات
    List<Map<String, dynamic>> plans = AppData.getMealPlans(isEnglish);

    return Scaffold(
      appBar: AppBar(
          title: Text(isEnglish ? "Meal Plans" : "الجداول الغذائية"),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: plans.length,
        itemBuilder: (context, index) {
          final plan = plans[index];

          return GestureDetector(
            onTap: () {
              // التحقق أولاً: هل يوجد ملف JSON مربوط بهذا الأسبوع؟
              if (plan['json_path'] != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => WeeklyPlanView(
                      planTitle: plan['title'],
                      isEnglish: isEnglish,
                      planFilePath:
                          plan['json_path'], // 👈 تمرير مسار الملف هنا
                    ),
                  ),
                );
              } else {
                // رسالة تظهر إذا لم يتم إضافة الملف بعد (بدلاً من انهيار التطبيق)
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(isEnglish
                        ? "Plan coming soon!"
                        : "الخطة ستتوفر قريباً!"),
                    backgroundColor: Colors.grey,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            child: Container(
              margin: EdgeInsets.only(bottom: 15),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                      color: (plan['color'] as Color).withOpacity(0.3)),
                  boxShadow: [BoxShadow(blurRadius: 5, color: Colors.black12)]),
              child: ListTile(
                contentPadding: EdgeInsets.all(15),
                leading: Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: (plan['color'] as Color).withOpacity(0.1),
                        shape: BoxShape.circle),
                    child: Icon(Icons.calendar_month, color: plan['color'])),
                title: Text(plan['title'],
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                subtitle: Text(plan['subtitle']),
                trailing:
                    Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
              ),
            ),
          );
        },
      ),
    );
  }
}
