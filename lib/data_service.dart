import 'dart:convert';

import 'package:flutter/services.dart';


class DataService {
  Future<Map<String, dynamic>> loadWeeklyPlan() async {
    // تأكدي أن هذا المسار مطابق تماماً لمكان الملف عندك
    String jsonString =
        await rootBundle.loadString('assets/data/week1_plan.json');

    final Map<String, dynamic> data = json.decode(jsonString);
    return data;
  }
}
