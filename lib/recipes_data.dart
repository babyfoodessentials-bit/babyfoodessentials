import 'package:flutter/material.dart';

class AppData {
  static List<Map<String, dynamic>> getMealPlans(bool isEnglish) {
    if (isEnglish) {
      return [
        // --- الأسبوع الأول (مربوط وجاهز) ---
        {
          'title': '4-6 Months plan',
          'subtitle': 'Food Introduction (28 days)',
          'image': 'assets/images/porridge.png',
          'color': Colors.green,
          'json_path': 'assets/data/weekly_plans/week1.json',
        },

        {
          'title': '7th Month Plan',
          'subtitle': '30 Days ',
          'image': 'assets/images/chicken_carrot.webp', // تأكدي أن الصورة نفسها
          'color': Colors.indigo,
          'json_path':
              'assets/data/weekly_plans/month_6_8.json', // نفس مسار الملف
        },
        {
          'title': '8th Month Plan',
          'subtitle': '2 meals + milk',
          'image': 'assets/images/chicken_carrot.webp',
          'color': const Color.fromARGB(255, 254, 123, 83),
          'json_path':
              'assets/data/weekly_plans/plan_8_months.json', // المسار الصحيح للملف
        },
        {
          'title': '9th Month Plan',
          'subtitle': '3 Meals + Milk',
          'color': Colors.deepPurple,
          'json_path': 'assets/data/weekly_plans/plan_9_months.json',
        },
        {
          'title': '10th Month Plan',
          'subtitle': '3 Meals + Milk',
          'color': Colors.orangeAccent,
          'json_path': 'assets/data/weekly_plans/plan_10_months.json',
        },
        {
          'title': '11th Month Plan',
          'subtitle': '3 Meals + Milk',
          'color': Colors.amber,
          'json_path': 'assets/data/weekly_plans/plan_11_months.json',
        },
        {
          'title': '12th Month Plan',
          'subtitle': '3 Meals + Milk',
          'color': Colors.purpleAccent,
          'json_path': 'assets/data/weekly_plans/plan_12_months.json',
        },
      ];
    } else {
      // --- النسخة العربية ---
      return [
        // الأسبوع الأول
        {
          'title': 'جدول 4-6 شهور',
          'subtitle': 'جدول ادخال الطعام (28 يوم)',
          'image': 'assets/images/porridge.png',
          'color': Colors.green,
          'json_path': 'assets/data/weekly_plans/week1.json',
        },
        // كارت الجدول الشهري7 شهور
        {
          'title': 'جدول الشهر السابع',
          'subtitle': ' وجبتين + 4-5 رضعات',
          'image': 'assets/images/chicken_carrot.webp', // صورة مناسبة
          'color': Colors.indigo, // لون مميز
          'json_path': 'assets/data/weekly_plans/month_6_8.json',
        },
        {
          'title': 'جدول الشهر الثامن',
          'subtitle': ' وجبتين + 4-5 رضعات',
          'color': const Color.fromARGB(255, 254, 123, 83),
          'json_path': 'assets/data/weekly_plans/plan_8_months.json',
        },
        {
          'title': 'جدول الشهر التاسع',
          'subtitle': '3 وجبات + 4 رضعات',
          'color': Colors.deepPurple,
          'json_path': 'assets/data/weekly_plans/plan_9_months.json',
        },
        {
          'title': 'جدول الشهر العاشر',
          'subtitle': '3 وجبات + 4 رضعات',
          'color': Colors.orangeAccent,
          'json_path': 'assets/data/weekly_plans/plan_10_months.json',
        },
        {
          'title': 'جدول الشهر الحادي عشر',
          'subtitle': '3 وجبات + 3 رضعات',
          'color': Colors.amber,
          'json_path': 'assets/data//weekly_plans/plan_11_months.json',
        },
        {
          'title': 'جدول الشهر الثاني عشر',
          'subtitle': '3 وجبات + 3 رضعات',
          'color': Colors.purpleAccent,
          'json_path': 'assets/data/weekly_plans/plan_12_months.json',
        },
      ];
    }
  }
}
