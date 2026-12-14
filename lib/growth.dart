import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'growth_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PersistentChecklist extends StatefulWidget {
  final List<String> items;
  final String uniqueId; // معرف فريد لكل عمر وقسم (مثلاً: 4-6_milestones)

  const PersistentChecklist({
    Key? key,
    required this.items,
    required this.uniqueId,
  }) : super(key: key);

  @override
  _PersistentChecklistState createState() => _PersistentChecklistState();
}

class _PersistentChecklistState extends State<PersistentChecklist> {
  // متغير لتخزين حالة كل عنصر (صح أو خطأ)
  Map<String, bool> _checkedStatus = {};

  @override
  void initState() {
    super.initState();
    _loadCheckboxStates();
  }

  // تحميل البيانات المحفوظة عند فتح الصفحة
  Future<void> _loadCheckboxStates() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      for (var item in widget.items) {
        // مفتاح التخزين يكون: المعرف الفريد + نص العنصر
        String key = '${widget.uniqueId}_$item';
        _checkedStatus[item] = prefs.getBool(key) ?? false;
      }
    });
  }

  // حفظ التغيير عند الضغط على المربع
  Future<void> _toggleCheckbox(String item, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    String key = '${widget.uniqueId}_$item';

    setState(() {
      _checkedStatus[item] = value;
    });

    await prefs.setBool(key, value);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: widget.items.map((item) {
        bool isChecked = _checkedStatus[item] ?? false;

        return Card(
          elevation: 1,
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          child: CheckboxListTile(
            title: Text(
              item,
              style: TextStyle(
                fontSize: 14,
                decoration: isChecked
                    ? TextDecoration.lineThrough
                    : null, // خط في المنتصف عند الانتهاء
                color: isChecked ? Colors.grey : Colors.black87,
              ),
            ),
            value: isChecked,
            activeColor: Colors.teal, // لون العلامة عند التفعيل
            onChanged: (bool? newValue) {
              if (newValue != null) {
                _toggleCheckbox(item, newValue);
              }
            },
          ),
        );
      }).toList(),
    );
  }
}

// ============================================================
// 1. الشاشة الرئيسية (تم التعديل لإزالة التبويبات العلوية)
// ============================================================
class GrowthView extends StatelessWidget {
  final bool isEnglish;
  final int initialIndex;

  const GrowthView({
    Key? key,
    required this.isEnglish,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // تحديد العنوان بناءً على الصفحة المعروضة
    String title = "";
    if (initialIndex == 0) {
      title = isEnglish ? "Growth Tracker" : "تتبع النمو";
    } else {
      title = isEnglish ? "Development Milestones" : "رحلة التطور";
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.teal,
        elevation: 0,
        // تم حذف الـ bottom: TabBar من هنا
      ),
      body: Container(
        color: Colors.grey[50],
        // بدلاً من TabBarView، نعرض الصفحة مباشرة بناءً على Index
        child: initialIndex == 0
            ? GrowthTrackerTab(isEnglish: isEnglish)
            : MilestonesTab(isEnglish: isEnglish),
      ),
    );
  }
}

// ============================================================
// 2. التبويب الأول: تتبع النمو (بدون تغيير)
// =============================================// import 'journey.dart'; // تأكدي من استيراد الملف الذي يحتوي على DevelopmentData

// import 'journey.dart'; // تأكدي من وجود هذا الملف للبيانات (DevelopmentData)

class GrowthTrackerTab extends StatefulWidget {
  final bool isEnglish;
  const GrowthTrackerTab({required this.isEnglish});
  @override
  _GrowthTrackerTabState createState() => _GrowthTrackerTabState();
}

class _GrowthTrackerTabState extends State<GrowthTrackerTab> {
  List<Map<String, dynamic>> records = [];
  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  bool isBoy = true;

  String weightStatus = "";
  String heightStatus = "";
  String relationStatus = "";
  Color resultColor = Colors.transparent;

  final Color primaryColor = const Color(0xFF00BFA6);
  final Color boyColor = const Color(0xFF90CAF9);
  final Color girlColor = const Color(0xFFF48FB1);

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('growth_records_v7', jsonEncode(records));
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('growth_records_v7')) {
      setState(() {
        records = List<Map<String, dynamic>>.from(
            jsonDecode(prefs.getString('growth_records_v7')!));
      });
    }
  }

  void _analyzeGrowth() {
    if (ageController.text.isEmpty ||
        weightController.text.isEmpty ||
        heightController.text.isEmpty) return;

    int age = int.tryParse(ageController.text) ?? 0;
    double weight = double.tryParse(weightController.text) ?? 0.0;
    double height = double.tryParse(heightController.text) ?? 0.0;

    // تأكدي من أن DevelopmentData معرف في مشروعك
    Map<int, Map<String, double>> standards =
        isBoy ? DevelopmentData.boysGrowth : DevelopmentData.girlsGrowth;

    int closestMonth = 0;
    int minDiff = 100;
    standards.keys.forEach((key) {
      if ((key - age).abs() < minDiff) {
        minDiff = (key - age).abs();
        closestMonth = key;
      }
    });

    Map<String, double> range = standards[closestMonth]!;

    String idealTxt = widget.isEnglish ? "Ideal ✅" : "مثالي ✅";
    String underTxt = widget.isEnglish ? "Underweight" : "وزن منخفض";
    String overTxt = widget.isEnglish ? "Overweight" : "وزن زائد";
    String shortTxt = widget.isEnglish ? "Short Stature" : "قصير القامة";
    String tallTxt = widget.isEnglish ? "Tall Stature" : "طويل القامة";
    String propTxt = widget.isEnglish ? "Proportionate ✅" : "جسم متناسق ✅";

    String wStatus = idealTxt;
    Color mainColor = Colors.green;
    if (weight < range['minW']!) {
      wStatus = underTxt;
      mainColor = Colors.orange;
    } else if (weight > range['maxW']!) {
      wStatus = overTxt;
      mainColor = Colors.orange;
    }

    String hStatus = idealTxt;
    if (height < range['minH']!) {
      hStatus = shortTxt;
    } else if (height > range['maxH']!) {
      hStatus = tallTxt;
    }

    String rStatus = propTxt;
    double bmi = weight / ((height / 100) * (height / 100));
    if (bmi < 13.5)
      rStatus = widget.isEnglish ? "Thin" : "نحيف";
    else if (bmi > 19.5)
      rStatus = widget.isEnglish ? "Excess" : "وزن زائد للطول";

    setState(() {
      weightStatus = wStatus;
      heightStatus = hStatus;
      relationStatus = rStatus;
      resultColor = mainColor;

      records.insert(0, {
        'date': DateTime.now().toString().split(' ')[0],
        'age': age.toString(),
        'weight': weight.toString(),
        'height': height.toString(),
        'gender': isBoy
            ? (widget.isEnglish ? "Boy" : "ولد")
            : (widget.isEnglish ? "Girl" : "بنت"),
        'wStatus': wStatus,
        'hStatus': hStatus,
        'rStatus': rStatus,
        'color': mainColor.value,
      });
    });

    _saveData();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          // ============================================================
          // 1. قسم اختيار الجنس (في المنتصف لوحده)
          // ============================================================
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.05), blurRadius: 10)
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildGenderIcon(
                      title: widget.isEnglish ? "Boy" : "ولد",
                      imagePath: 'assets/images/avatar_boy.webp',
                      isSelected: isBoy,
                      color: boyColor,
                      onTap: () => setState(() => isBoy = true),
                    ),
                    const SizedBox(width: 30),
                    _buildGenderIcon(
                      title: widget.isEnglish ? "Girl" : "بنت",
                      imagePath: 'assets/images/avatar_girl.webp',
                      isSelected: !isBoy,
                      color: girlColor,
                      onTap: () => setState(() => isBoy = false),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ============================================================
          // 2. حقول الإدخال (العمر + الوزن + الطول) في صف واحد
          // ============================================================
          Row(
            children: [
              // حقل العمر
              Expanded(
                child: _buildInputCard(
                  label: widget.isEnglish ? "Age (Mo)" : "العمر (شهر)",
                  icon: Icons.calendar_today,
                  controller: ageController,
                ),
              ),
              const SizedBox(width: 10),

              // حقل الوزن
              Expanded(
                child: _buildInputCard(
                  label: widget.isEnglish ? "Weight (kg)" : "الوزن (kg)",
                  icon: Icons.monitor_weight_outlined,
                  controller: weightController,
                ),
              ),
              const SizedBox(width: 10),

              // حقل الطول
              Expanded(
                child: _buildInputCard(
                  label: widget.isEnglish ? "Height (cm)" : "الطول (cm)",
                  icon: Icons.height,
                  controller: heightController,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          // ============================================================
          // 3. زر التحليل
          // ============================================================
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _analyzeGrowth,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 3,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.analytics_outlined, color: Colors.white),
                  const SizedBox(width: 10),
                  Text(
                    widget.isEnglish ? "Analyze Now" : "تحليل شامل الآن",
                    style: GoogleFonts.cairo(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          // ============================================================
          // 5. النتائج الطبية
          // ============================================================
          if (weightStatus.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    blurRadius: 15,
                    spreadRadius: 5,
                    offset: const Offset(0, 5),
                  ),
                ],
                border: Border(
                  right: BorderSide(
                    color: _getStatusColor(weightStatus),
                    width: 5,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.assignment_turned_in_rounded,
                          color: Colors.teal[700], size: 28),
                      const SizedBox(width: 10),
                      Text(
                        widget.isEnglish
                            ? "Medical Analysis"
                            : "التقرير الطبي المفصل",
                        style: GoogleFonts.cairo(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[800],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 30, thickness: 1),
                  _buildResultRow(
                    label: widget.isEnglish ? "Weight Status:" : "حالة الوزن:",
                    value: weightStatus,
                    icon: Icons.monitor_weight_outlined,
                  ),
                  _buildResultRow(
                    label: widget.isEnglish ? "Height Status:" : "حالة الطول:",
                    value: heightStatus,
                    icon: Icons.height,
                  ),
                  _buildResultRow(
                    label: widget.isEnglish ? "Wt.for height:" : "تناسق الجسم:",
                    value: relationStatus,
                    icon: Icons.accessibility_new_rounded,
                    isLast: true,
                  ),
                ],
              ),
            ),

          // ============================================================
          // 4. الرسوم البيانية (الوزن + الطول)
          // ============================================================

          // --- منحنى الوزن ---
          GrowthChart(
            isBoy: isBoy,
            chartType: ChartType.weight,
            currentAge: double.tryParse(ageController.text),
            currentValue: double.tryParse(weightController.text),
          ),

          const SizedBox(height: 20),

          // --- منحنى الطول ---
          GrowthChart(
            isBoy: isBoy,
            chartType: ChartType.height,
            currentAge: double.tryParse(ageController.text),
            currentValue: double.tryParse(heightController.text),
          ),

          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // --- دوال المساعدة للتصميم ---

  // 1. أيقونة الجنس (تم استعادة التصميم الأصلي الكبير)
  Widget _buildGenderIcon({
    required String title,
    required String imagePath,
    required bool isSelected,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // تصميم الأفاتار الكبير الأصلي
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? color : Colors.transparent,
                width: 3,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                          color: color.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2)
                    ]
                  : [],
            ),
            child: CircleAvatar(
              radius: 30, // حجم كبير كما كان في السابق
              backgroundColor: Colors.grey[100],
              backgroundImage: AssetImage(imagePath),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: GoogleFonts.cairo(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.black87 : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  // 2. كارت الإدخال
  Widget _buildInputCard({
    required String label,
    required IconData icon,
    required TextEditingController controller,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.teal[300], size: 22),
          labelStyle: GoogleFonts.cairo(color: Colors.grey[600], fontSize: 14),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        ),
      ),
    );
  }

  // 3. سطر النتيجة
  Widget _buildResultRow({
    required String label,
    required String value,
    required IconData icon,
    bool isLast = false,
  }) {
    Color statusColor = _getStatusColor(value);

    return Column(
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.grey[600], size: 20),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  CircleAvatar(radius: 4, backgroundColor: statusColor),
                  const SizedBox(width: 6),
                  Text(
                    value,
                    style: GoogleFonts.cairo(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (!isLast) const SizedBox(height: 15),
      ],
    );
  }

  // 4. تحديد اللون
  Color _getStatusColor(String status) {
    if (status.contains("مثالي") ||
        status.contains("Normal") ||
        status.contains("Ideal") ||
        status.contains("طبيعي") ||
        status.contains("جسم متناسق") ||
        status.contains("Proportionate")) {
      return Colors.green;
    } else if (status.contains("خطر") || status.contains("Severe")) {
      return Colors.red;
    } else {
      return Colors.orange[700]!;
    }
  }
} // 4. تحديد اللون

Color _getStatusColor(String status) {
  if (status.contains("مثالي") ||
      status.contains("Normal") ||
      status.contains("Ideal") ||
      status.contains("طبيعي") ||
      status.contains("جسم متناسق") ||
      status.contains("Proportionate")) {
    return Colors.green;
  } else if (status.contains("خطر") || status.contains("Severe")) {
    return Colors.red;
  } else {
    return Colors.orange[700]!;
  }
}

// ============================================================
// 3. التبويب الثاني: رحلة التطور (بدون تغيير)
// ============================================================
class MilestonesTab extends StatelessWidget {
  final bool isEnglish;
  const MilestonesTab({required this.isEnglish});

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> milestones =
        DevelopmentData.getMilestones(isEnglish);

    return ListView.separated(
      padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      itemCount: milestones.length,
      separatorBuilder: (context, index) => SizedBox(height: 12),
      itemBuilder: (context, index) {
        final item = milestones[index];
        final Color baseColor = item['color'];

        return GestureDetector(
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => MilestoneDetailScreen(
                        data: item, isEnglish: isEnglish, color: baseColor)));
          },
          child: Container(
            height: 75,
            decoration: BoxDecoration(
              color: baseColor,
              borderRadius: BorderRadius.circular(40), // شكل كبسولة
              boxShadow: [
                BoxShadow(
                    color: baseColor.withOpacity(0.4),
                    blurRadius: 8,
                    offset: Offset(0, 4))
              ],
            ),
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Icon(item['icon'], color: Colors.white, size: 30),
                ),
                Expanded(
                  child: Text(
                    item['age'] +
                        (isEnglish ? ": Milestones" : ": أهم التطورات"),
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2.0),
                  child: Icon(
                      isEnglish
                          ? Icons.arrow_forward_ios
                          : Icons.arrow_back_ios_new,
                      color: Colors.white.withOpacity(0.8),
                      size: 20),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// 4. شاشة التفاصيل (بدون تغيير)
// ============================================================
// تأكدي من وجود هذه المكتبة لفتح الروابط إذا كانت مستخدمة

class MilestoneDetailScreen extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool isEnglish;
  final Color color;

  const MilestoneDetailScreen({
    Key? key,
    required this.data,
    required this.isEnglish,
    required this.color,
  }) : super(key: key);

  @override
  _MilestoneDetailScreenState createState() => _MilestoneDetailScreenState();
}

class _MilestoneDetailScreenState extends State<MilestoneDetailScreen> {
  // متغير لتخزين حالة الـ Checkbox
  Map<String, bool> _checkedState = {};

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // 1. تحميل البيانات
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      // تحميل حالة المهارات
      List<dynamic> milestones = widget.data['milestones'];
      for (int i = 0; i < milestones.length; i++) {
        String key = "${widget.data['age']}_milestone_$i";
        _checkedState[key] = prefs.getBool(key) ?? false;
      }

      // تحميل حالة النصائح
      List<dynamic> tips = widget.data['tips'];
      for (int i = 0; i < tips.length; i++) {
        String key = "${widget.data['age']}_tip_$i";
        _checkedState[key] = prefs.getBool(key) ?? false;
      }
    });
  }

  // 2. حفظ الحالة عند التغيير
  Future<void> _toggleCheckbox(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _checkedState[key] = value;
    });
    await prefs.setBool(key, value);
  }

  // 3. دالة إعادة التعيين (Reset) للنصائح فقط - (الإضافة الجديدة)
  Future<void> _resetTips() async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> tips = widget.data['tips'];

    setState(() {
      for (int i = 0; i < tips.length; i++) {
        String key = "${widget.data['age']}_tip_$i";
        _checkedState[key] = false; // تصفير الحالة محلياً
        prefs.setBool(key, false); // تصفير الحالة في الذاكرة
      }
    });

    // إظهار رسالة تأكيد صغيرة
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.isEnglish
            ? "Tips reset successfully"
            : "تمت إعادة تعيين النصائح"),
        duration: Duration(seconds: 1),
        backgroundColor: Colors.grey[800],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          title: Text(
            widget.data['age'],
            style: const TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.black),
          bottom: TabBar(
            labelColor: widget.color,
            unselectedLabelColor: Colors.grey,
            indicatorColor: widget.color,
            indicatorWeight: 3,
            tabs: [
              Tab(
                icon: const Icon(Icons.check_circle_outline),
                text: widget.isEnglish ? "Skills" : "المهارات",
              ),
              Tab(
                icon: const Icon(Icons.lightbulb_outline),
                text: widget.isEnglish ? "Tips" : "نصائح",
              ),
              Tab(
                icon: const Icon(Icons.warning_amber_rounded),
                text: widget.isEnglish ? "Alerts" : "انتبه",
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // 1. المهارات
            _buildChecklist(
              widget.data['milestones'],
              "milestone",
              widget.color,
            ),

            // 2. النصائح (تم تعديلها لإضافة زر Reset)
            _buildTipsChecklist(
              widget.data['tips'],
              "tip",
              Colors.amber[700]!,
            ),

            // 3. علامات الخطر
            _buildStaticList(
              widget.data['redFlags'],
              Colors.red[700]!,
              Icons.warning_rounded,
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget قائمة المهارات ---
  Widget _buildChecklist(List<dynamic> items, String typeKey, Color color) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        String key = "${widget.data['age']}_${typeKey}_$index";
        bool isChecked = _checkedState[key] ?? false;

        return Container(
          decoration: BoxDecoration(
            color: isChecked ? color.withOpacity(0.1) : Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isChecked ? color : Colors.grey.shade300,
              width: 1.5,
            ),
          ),
          child: CheckboxListTile(
            activeColor: color,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            title: Text(
              items[index].toString(),
              style: TextStyle(
                fontSize: 16,
                height: 1.4,
                color: isChecked ? Colors.black54 : Colors.black87,
                decoration: isChecked ? TextDecoration.lineThrough : null,
              ),
            ),
            value: isChecked,
            onChanged: (val) {
              if (val != null) _toggleCheckbox(key, val);
            },
            secondary: Icon(
              isChecked ? Icons.check_circle : Icons.circle_outlined,
              color: color,
            ),
          ),
        );
      },
    );
  }

  // --- Widget قائمة النصائح (مع زر Reset) ---
  Widget _buildTipsChecklist(List<dynamic> items, String typeKey, Color color) {
    return Column(
      children: [
        // زر إعادة التعيين في الأعلى
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: _resetTips,
                icon: Icon(Icons.refresh, size: 18, color: Colors.grey[700]),
                label: Text(
                  widget.isEnglish ? "Reset All" : "إعادة تعيين",
                  style: TextStyle(
                      color: Colors.grey[800], fontWeight: FontWeight.bold),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.grey[200],
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            ],
          ),
        ),

        // القائمة
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: items.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              String key = "${widget.data['age']}_${typeKey}_$index";
              bool isChecked = _checkedState[key] ?? false;

              String text = "";
              String? image;
              String? link;
              String? linkTitle;

              if (item is Map) {
                text = item['text'];
                image = item['image'];
                link = item['link'];
                linkTitle = widget.isEnglish ? "Buy Toy" : "شراء اللعبة";
              } else {
                text = item.toString();
              }

              return Container(
                decoration: BoxDecoration(
                  color: isChecked ? color.withOpacity(0.1) : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isChecked ? color : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    CheckboxListTile(
                      activeColor: color,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      title: Text(
                        text,
                        style: TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: isChecked ? Colors.black54 : Colors.black87,
                          decoration:
                              isChecked ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      value: isChecked,
                      onChanged: (val) {
                        if (val != null) _toggleCheckbox(key, val);
                      },
                      secondary: Icon(
                        isChecked ? Icons.lightbulb : Icons.lightbulb_outline,
                        color: color,
                      ),
                    ),
                    if (image != null && image.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            image,
                            height: 150,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => const SizedBox(),
                          ),
                        ),
                      ),
                    if (link != null && link.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.shopping_cart, size: 18),
                            label: Text(linkTitle ?? "Link"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: color,
                              foregroundColor: Colors.white,
                              elevation: 0,
                            ),
                            onPressed: () async {
                              final Uri url = Uri.parse(link!);
                              if (!await launchUrl(url)) {
                                throw Exception('Could not launch $link');
                              }
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // --- Widget لقائمة التنبيهات (Red Flags) ---
  Widget _buildStaticList(List<dynamic> items, Color color, IconData icon) {
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 15),
              Expanded(
                child: Text(
                  items[index].toString(),
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.4,
                    color: Colors.black87,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// 5. البيانات (بدون تغيير)
// ============================================================
class DevelopmentData {
  static final Map<int, Map<String, double>> boysGrowth = {
    0: {'minW': 2.5, 'maxW': 4.4, 'minH': 46.1, 'maxH': 53.7},
    1: {'minW': 3.4, 'maxW': 5.8, 'minH': 50.8, 'maxH': 58.6},
    2: {'minW': 4.3, 'maxW': 7.1, 'minH': 54.4, 'maxH': 62.4},
    3: {'minW': 5.0, 'maxW': 8.0, 'minH': 57.3, 'maxH': 65.5},
    4: {'minW': 5.6, 'maxW': 8.7, 'minH': 59.7, 'maxH': 68.0},
    5: {'minW': 6.0, 'maxW': 9.3, 'minH': 61.7, 'maxH': 70.1},
    6: {'minW': 6.4, 'maxW': 9.8, 'minH': 63.3, 'maxH': 71.9},
    9: {'minW': 7.1, 'maxW': 11.0, 'minH': 67.5, 'maxH': 76.5},
    12: {'minW': 7.7, 'maxW': 12.0, 'minH': 71.0, 'maxH': 80.5},
    // 18: {'minW': 8.8, 'maxW': 13.7, 'minH': 76.9, 'maxH': 87.7},
    // 24: {'minW': 9.7, 'maxW': 15.3, 'minH': 81.7, 'maxH': 93.9},
  };

  static final Map<int, Map<String, double>> girlsGrowth = {
    0: {'minW': 2.4, 'maxW': 4.2, 'minH': 45.4, 'maxH': 52.9},
    1: {'minW': 3.2, 'maxW': 5.5, 'minH': 49.8, 'maxH': 57.6},
    2: {'minW': 3.9, 'maxW': 6.6, 'minH': 53.0, 'maxH': 61.1},
    3: {'minW': 4.5, 'maxW': 7.5, 'minH': 55.6, 'maxH': 64.0},
    4: {'minW': 5.0, 'maxW': 8.2, 'minH': 57.8, 'maxH': 66.4},
    5: {'minW': 5.4, 'maxW': 8.8, 'minH': 59.6, 'maxH': 68.5},
    6: {'minW': 5.7, 'maxW': 9.3, 'minH': 61.2, 'maxH': 70.3},
    9: {'minW': 6.5, 'maxW': 10.5, 'minH': 65.3, 'maxH': 75.0},
    12: {'minW': 7.0, 'maxW': 11.5, 'minH': 68.9, 'maxH': 79.2},
    // 18: {'minW': 8.1, 'maxW': 13.2, 'minH': 74.9, 'maxH': 86.5},
    // 24: {'minW': 9.0, 'maxW': 14.8, 'minH': 80.0, 'maxH': 92.9},
  };

  static List<Map<String, dynamic>> getMilestones(bool isEnglish) {
    if (isEnglish) {
      return [
        {
          'age': '4-6 Months',
          'title': 'Rolling & Discovery',
          'color': Color(0xFF81C784),
          'icon': Icons.accessibility_new,
          'milestones': [
            'Rolls over from tummy to back.',
            'Begins to sit with support.',
            'Holds head steady without support.',
            'Reaches for toys with both hands.',
            'Brings hands to mouth (exploring).',
            'Responds to sounds and voices.'
          ],
          'tips': [
            {
              'text': 'Tummy time daily to strengthen neck.',
              'image': 'assets/images/tummy_time.png',
              // 'link': 'https://www.amazon.com/tummy-time-mat'
            },
            {'text': 'Place toys slightly out of reach.'},
            {'text': 'Play Peek-a-boo.'},
            {'text': 'Talk and sing to your baby often.'},
            {'text': 'Allow safe mouthing of objects.'},
            {'text': 'Limit screen time (video calling only).'}
          ],
          'redFlags': [
            'Doesn\'t watch things as they move.',
            'Doesn\'t smile at people.',
            'Can\'t hold head steady.',
            'Doesn\'t coo or make sounds.',
            'Doesn\'t bring things to mouth.'
          ]
        },
        {
          'age': '7-8 Months',
          'title': 'Crawling',
          'color': Color(0xFF64B5F6),
          'icon': Icons.directions_run,
          'milestones': [
            'Sits without support.',
            'Starts dragging or crawling.',
            'Passes items from one hand to another.',
            'Understands "No".',
            'Plays "peek-a-boo".',
            'Stranger anxiety begins.'
          ],
          'tips': [
            {
              'text': 'Put toys on the floor to encourage crawling.',
              // 'link': 'https://amazon.com/crawling-toy'
            },
            {'text': 'Read colorful board books.'},
            {'text': 'Play "my turn, your turn" with toys.'},
            {'text': 'Teach waving "bye-bye".'},
            {'text': 'Practice self-feeding with fingers.'},
            {'text': 'Repeat sounds baby makes.'}
          ],
          'redFlags': [
            'Cannot sit on own.',
            'Doesn\'t babble (mama, baba).',
            'Doesn\'t respond to own name.',
            'Doesn\'t look where you point.'
          ]
        },
        {
          'age': '9-10 Months',
          'title': 'Standing & Play',
          'color': Color(0xFFE57373),
          'icon': Icons.accessibility,
          'milestones': [
            'Pulls to stand.',
            'Crawls well.',
            'Uses pincer grasp (thumb and finger).',
            'Understands "no".',
            'Makes a lot of different sounds.',
            'Copies gestures.'
          ],
          'tips': [
            {'text': 'Provide safe furniture to pull up on.'},
            {'text': 'Play hide and seek with toys.'},
            {'text': 'Give finger foods.'},
            {'text': 'Name objects you use.'},
            {'text': 'Encourage clapping and waving.'}
          ],
          'redFlags': [
            'Doesn\'t sit with help.',
            'Doesn\'t babble.',
            'Doesn\'t respond to name.',
            'Doesn\'t recognize familiar people.'
          ]
        },
        {
          'age': '11-12 Months',
          'title': 'Walking & Talking',
          'color': Color(0xFFFFB74D),
          'icon': Icons.directions_walk,
          'milestones': [
            'Cruises (walks holding furniture).',
            'May take first steps.',
            'Says "mama" or "dada" meaningfully.',
            'Follows simple one-step commands.',
            'Uses simple gestures (shaking head no).'
          ],
          'tips': [
            {'text': 'Encourage walking with push toys.'},
            {'text': 'Read simple books.'},
            {'text': 'Talk to your baby constantly.'},
            {'text': 'Play stacking games.'},
            {'text': 'Give them a spoon to hold.'}
          ],
          'redFlags': [
            'Doesn\'t crawl.',
            'Cannot stand when supported.',
            'Doesn\'t search for things that you hide.',
            'Doesn\'t say single words.'
          ]
        },
        {
          'age': '15 Months',
          'title': 'Curiosity',
          'color': Color(0xFF9575CD),
          'icon': Icons.nordic_walking,
          'milestones': [
            'Walks alone.',
            'Drinks from a cup.',
            'Says 3-5 words.',
            'Points to what they want.',
            'Follows simple commands.'
          ],
          'tips': [
            {'text': 'Encourage walking on different surfaces.'},
            {'text': 'Provide push and pull toys.'},
            {'text': 'Name body parts.'},
            {'text': 'Let them feed themselves.'},
            {'text': 'Limit screen time.'}
          ],
          'redFlags': [
            'Doesn\'t walk.',
            'Doesn\'t speak at least 6 words.',
            'Doesn\'t notice or mind when you leave.',
            'Loses skills they had.'
          ]
        },
        // {
        //   'age': '18 Months',
        //   'title': 'Independence',
        //   'color': Color(0xFFD4E157),
        //   'icon': Icons.brush,
        //   'milestones': [
        //     'Walks up steps and runs.',
        //     'Says several single words.',
        //     'Points to show interest.',
        //     'Pretends to feed a doll.',
        //     'May have temper tantrums.'
        //   ],
        //   'tips': [
        //     {'text': 'Encourage pretend play.'},
        //     {'text': 'Read books and ask "what is that?".'},
        //     {'text': 'Sing songs with actions.'},
        //     {'text': 'Praise good behavior.'},
        //     {'text': 'Allow exploration in safe areas.'}
        //   ],
        //   'redFlags': [
        //     'Doesn\'t point to show things.',
        //     'Doesn\'t copy others.',
        //     'Doesn\'t gain new words.',
        //     'Doesn\'t know what familiar things are for.'
        //   ]
        // },
        // {
        //   'age': '2 Years (24 Months)',
        //   'title': 'Sentences',
        //   'color': Color(0xFF4DB6AC),
        //   'icon': Icons.emoji_people,
        //   'milestones': [
        //     'Says sentences with 2-4 words.',
        //     'Follows simple instructions.',
        //     'Kicks a ball.',
        //     'Begins to run.',
        //     'Sorts shapes and colors.'
        //   ],
        //   'tips': [
        //     {'text': 'Ask them to help with simple tasks.'},
        //     {'text': 'Play with other children.'},
        //     {'text': 'Encourage drawing and coloring.'},
        //     {'text': 'Teach them names of body parts and animals.'},
        //     {'text': 'Read daily.'}
        //   ],
        //   'redFlags': [
        //     'Doesn\'t use 2-word phrases.',
        //     'Doesn\'t know what to do with common things.',
        //     'Doesn\'t copy actions and words.',
        //     'Doesn\'t follow simple instructions.',
        //     'Lose skills they had.'
        //   ]
        // },
      ];
    } else {
      // Arabic Data
      return [
        {
          'age': '4-6 أشهر',
          'color': Color(0xFF81C784),
          'icon': Icons.accessibility_new,
          'milestones': [
            'التدحرج: العديد من الأطفال يستطيعون التدحرج في كلا الاتجاهين.',
            'الجلوس: يبدأ الطفل في محاولة الجلوس.',
            'التحكم في الرأس: يتحسن قوة الرأس والرقبة.',
            'الوصول والإمساك: يظهر تنسيق أفضل بين اليد والعين.',
            'إدخال الأشياء إلى الفم: يصبح استكشاف الأشياء عن طريق الفم سلوكًا شائعًا.',
            'معالم التقدم المعرفي: الفضول، استقرار الأشياء، السبب والنتيجة، اللعب والتفاعل.',
            "استقرار الأشياء: يبدا الطفل في فهم ان الاشياء تستمر فالوجود حتى عندما لا تكون في مجال رؤيته",
            "قد يبدا في اظهار تفضيلات معينة تجاه الالعاب او الانشطة",
            'التطور الحسي: استكشاف الملمس، التحفيز البصري، اللعب بالأصوات.',
            'تطور اللغة: يصدر أصواتاً (أووه، آآه)، يرد عليك بالأصوات، يلف رأسه تجاه صوتك.',
            "التطور الاجتماعي و العاطفي: يبتسم من تلقاء نفسه للفت انتباهك، ويضحك ضحكة خافته"
          ],
          'tips': [
            {
              'text': 'ينصح بممارسة وقت البطن يوميًا.',
              'image': 'assets/images/tummy_time_ar.png',
              // 'link': 'https://amazon.sa/tummy-mat'
            },
            {'text': 'ساعد طفلك على ممارسة الجلوس مع الدعم.'},
            {'text': 'قم بوضع الألعاب بعيدًا عن متناول الأطفال.'},
            {'text': 'استمتع بلعبة الغميضة.'},
            {'text': 'قدم ألعابا تصدر أصواتا أو تضيء.'},
            {'text': 'وقت الاستكشاف: تقديم أشياء آمنة بأشكال وملمس متنوع.'},
            {'text': 'تحدث مع طفلك عن يومك واقرأ الكتب.'},
            {'text': 'الاستجابة للثرثرة: تعزيز المحادثات.'},
            {'text': 'اللعب أمام المرآة.'},
            {'text': "تقديم انماط ذات تباين عال واشياء ملونة"},
            {'text': "تقديم العاب باحجام متنوعه للتدريب على الامساك"}
          ],
          'redFlags': [
            'لا يتواصل معك من خلال النظر.',
            'لا يراقب الأشياء المتحركة بعينيه.',
            'لا يتوجه نحو الأصوات.',
            'لديه تحكم ضعيف في الرأس.',
            'لا يجلس بمساعدتك.',
            'لا يتمكن من الوصول إلى الأشياء.'
          ]
        },
        {
          'age': '7-8 أشهر',
          'color': Color(0xFF64B5F6),
          'icon': Icons.directions_run,
          'milestones': [
            'التطور الحركي: الجلوس بدون دعم، الزحف، الوقوف (سحب النفس)، تطوير قبضة الملقط.',
            'التقدم المعرفي: ثبات الأشياء، حل المشكلات البسيطة، تحسين الذاكرة، السبب والنتيجة, زيادة مدى الانتباه، القدرة على التركيز على الانشطة لفتره زمنية ممتده.',
            "تحسين التنسيق بين اليد والعين، تعزيز القدرة على الامساك بالاشياء والتلاعب بها",
            'تطور اللغة: الثرثرة (أصوات ساكنة)، الاستجابة للأوامر البسيطة ("لا")، التعرف على الاسم، التواصل غير اللفظي (التلويح).',
            'التطور الاجتماعي: قلق الغرباء، قلق الانفصال، التعبير عن المشاعر، تفضيل أشخاص معينين.',
            "التطور الحسي: ادراك العمق: مواصلة التقدم، استكشاف القوام، ملامسة الاسطح المتنوعه والاحساس بها، والتتبع البصري"
          ],
          'tips': [
            {'text': 'كرري الأصوات التي يصدرها طفلك وقولي كلمات بسيطة.'},
            {
              'text': 'ضعي الألعاب بعيدة قليلاً لتشجيعه على الزحف.',
              // 'link': 'https://amazon.sa/crawling-toy'
            },
            {'text': 'علمي طفلك التلويح "إلى اللقاء" أو هز الرأس "لا".'},
            {'text': 'الإشارة البسيطة للأطفال.'},
            {'text': 'العبي معه الغميضة.'},
            {'text': 'اجلسي بجوار طفلك، واستمتعا بوقت الوجبات معا'},
            {
              'text':
                  'ساعدي طفلك على الاعتياد على الاطعمة مختلفة المذاق والملمس'
            },
            {'text': "امنحيه فرصة لتجربة الاطعمة مرارا وتكرارا"},
            {
              'text': 'تفريغ المكعبات من حاوية وإرجاعها.',
              // 'link': 'https://amazon.sa/blocks'
            },
            {'text': 'اقرئي لطفلك.'},
            {'text': 'اسمحي له بالتدرب على إطعام نفسه.'},
            {'text': 'قولي "إلى اللقاء" بسرعة وبهجة عند المغادرة.'}
          ],
          'redFlags': [
            'لا يستطيع الجلوس بمساعدتك.',
            "لا يتواصل معك خلال النظر",
            "لا يراقب الاشياء المتحركة يعينه",
            "لا يحرك رأسه نحو الاصوات",
            'لا يستجيب عند مناداة اسمه.',
            'يشعر بالاسترخاء أو التصلب الشديد.',
            'يستخدم يداً واحدة أكثر من الأخرى.',
            'يجد صعوبة في تناول الأطعمة الصلبة.'
          ]
        },
        {
          'age': '9-10 أشهر',
          'color': Color(0xFFE57373),
          'icon': Icons.accessibility,
          'milestones': [
            'التطور الجسدي: الزحف الجيد، الوقوف (سحب النفس)، المهارات الحركية الدقيقة (قبضة الملقط)، خطوات ما قبل المشي، التقاط الاشياء الصغيره باستخدام الابهام والسبابة.',
            'التقدم المعرفي: ثبات الأشياء (عميق)، التقليد، حل المشكلات، التصنيف، الذاكرة.',
            'تطور اللغة: الثرثرة (ماما، دادا)، الفهم (كلمات أكثر)، اتباع التوجيهات (خطوة واحدة)، الإيماءات.',
            'التطور الاجتماعي: قلق الانفصال (ذروة)، المرجعية الاجتماعية، التفضيلات، العواطف، اللعب التفاعلي.',
            'التطور الحسي: الاستكشاف بجميع الحواس، إدراك العمق:تحسين مستمر في تقدير المسافات، تفضيلات الذوق.'
          ],
          'tips': [
            {'text': 'اجعل العالم المحيط آمناً للتجول.'},
            {'text': 'قدم الدعم للوقوف والتحرك.'},
            {'text': 'تمارين القدرات الحركية الدقيقة (أشياء صغيرة آمنة).'},
            {'text': 'تجربة البحث عن الأشياء (اخفاء الألعاب).'},
            {'text': 'تقديم ألغاز سهلة وتعلم البناء (الكتل).'},
            {'text': 'تشجيع التعلم بالتقليد.'},
            {'text': 'إثراء يومي: شرح الأنشطة، التسمية، القراءة.'},
            {'text': 'الألعاب العكسية (المرآة)، ألعاب الاختباء.'}
          ],
          'redFlags': [
            'لا يمكنهم الجلوس بمفردهم.',
            'لا يتحدث.',
            'لا يوجه رأسه نحو الأصوات المختلفة.',
            'لا يستجيب لصوتك وابتسامتك.',
            'لا يتواصل معك من خلال النظر.'
          ]
        },
        {
          'age': '11-12 شهراً',
          'color': Color(0xFFFFB74D),
          'icon': Icons.directions_walk,
          'milestones': [
            'التطور الجسدي: المشي (مستقل أو وشيك)، التسلق، المهارات الدقيقة، الرمي، التغذية (استخدام الأدوات).',
            'التقدم المعرفي: ثبات الأشياء (متقدم)، السبب والنتيجة، حل المشكلات، الذاكرة، التقليد.',
            'تطور اللغة: الكلمات الأولى، الفهم، اتباع التعليمات المكونة من خطوة واحدة، الإيماءات للتعبير عن الرغبات والاحتياجات، الثرثرة.',
            'التطور الاجتماعي: قلق الانفصال (أقل)، اللعب الاجتماعي (الموازي)، العواطف، الاستقلال، التعل بمقدمي الرعاية الاساسيين.',
            'التطور الحسي: الاستكشاف، تفضيلات الذوق، المعالجة الحسية.',
            "النوم الليلي: ينام العديد من الاشخاص طوال الليل، الا ان اضرابات النوم قد تحدث",
            "التغذية الذاتية تعزيز الرغبه والقدره على التغذية الذاتية"
          ],
          'tips': [
            {'text': 'الدردشة والتواصل حول الروتين اليومي.'},
            {'text': 'استجب لثرثرة طفلك بحماس.'},
            {'text': 'احتفلي بالإنجاز (عندما ينطق دادا أو ماما).'},
            {'text': 'إثارة الخيال (المكعبات والصناديق).'},
            {'text': 'استكشف العالم (خارج المنزل).'},
            {'text': 'تعزيز حب القراءة.'},
            {'text': 'ابدأ في الحركة (الزحف والتسلق).'}
          ],
          'redFlags': [
            'لا يزحف.',
            'لا يقف حتى مع مساعدة.',
            'فقدان مهارات سابقة.',
            'لا ينطق كلمات بسيطة.'
          ]
        },
        {
          'age': '15 شهراً',
          'color': Color(0xFF9575CD),
          'icon': Icons.nordic_walking,
          'milestones': [
            'يقلد الأطفال الآخرين أثناء اللعب.',
            'يريك الأشياء التي يحبها.',
            'يصفق عند الحماس ويحضن الدمى.',
            'يظهر العاطفة (يعانقك، يقبلك).',
            'يحاول قول كلمة أو كلمتين بجانب "ماما".',
            'ينظر إلى شيء مألوف عند ذكر اسمه.',
            'يتبع التوجيهات (إشارة وكلمات).',
            'يشير ليطلب شيئاً.',
            'يحاول استخدام الأشياء (هاتف، كوب).',
            'يمشي بضع خطوات بمفرده.',
            'يستخدم أصابعه لإطعام نفسه.'
          ],
          'tips': [
            {'text': 'شجعيه على اللعب التخيلي (إطعام دمية).'},
            {'text': 'ساعديه على تعلم المشاعر.'},
            {'text': 'اسأليه أسئلة بسيطة (ما هذا؟).'},
            {'text': 'اتركيه يستخدم كوباً بدون غطاء.'},
            {'text': 'أعطيه خيارات بسيطة.'},
            {'text': 'حافظي على روتين ثابت.'},
            {'text': 'حددي وقت الشاشة.'},
            {'text': 'تحدثي معه وجهاً لوجه وعلميه أسماء الجسم.'}
          ],
          'redFlags': [
            'لا يشير ليري الأشياء.',
            'لا يمشي.',
            'لا يعرف الأشياء المألوفة.',
            'لا يحاول تقليد الآخرين.',
            'فقدان مهارات سابقة.'
          ]
        },
        // {
        //   'age': '18 شهراً',
        //   'color': Color(0xFFD4E157),
        //   'icon': Icons.brush,
        //   'milestones': [
        //     'يبتعد عنك، لكن ينظر ليتأكد من وجودك.',
        //     'يشير ليريك شيئاً.',
        //     'يساعدك في إلباسه.',
        //     'يمشي دون مساعدة.',
        //     'يشخبط ويشرب من كوب.',
        //     'يطعم نفسه ويستخدم الملعقة.',
        //     'يتسلق الأثاث.',
        //     'يحاول قول 3 كلمات أو أكثر.',
        //     'يتبع تعليمات من خطوة واحدة.',
        //     'يقلدك في الأعمال المنزلية.',
        //     'يلعب بالألعاب بطريقة بسيطة.'
        //   ],
        //   'tips': [
        //     {'text': 'علميه السلوكيات المرغوبة.'},
        //     {'text': 'تحدثي عما تفعلينه.'},
        //     {'text': 'ابني على كلامه.'},
        //     {'text': 'أعيدي توجيهه بسرعة عند الخطر.'},
        //     {'text': 'وفري أماكن آمنة للاستكشاف.'},
        //     {'text': 'استجيبي لكلماته وإشاراته.'},
        //     {'text': 'حددي وقت الشاشة.'},
        //     {'text': 'ساعديه على اعتياد الأطعمة المختلفة.'}
        //   ],
        //   'redFlags': [
        //     'لا يمشي.',
        //     'يعرف أقل من 6 كلمات.',
        //     'لا يلاحظ مغادرتك.',
        //     'لا يشير ليري الأشياء.',
        //     'فقدان مهارات سابقة.'
        //   ]
        // },
        // {
        //   'age': 'سنتين (24 شهراً)',
        //   'color': Color(0xFF4DB6AC),
        //   'icon': Icons.emoji_people,
        //   'milestones': [
        //     'يلاحظ مشاعر الآخرين.',
        //     'ينظر لوجهك ليرى رد فعلك.',
        //     'يشير للأشياء في الكتاب.',
        //     'يقول جملة من كلمتين.',
        //     'يشير لأجزاء الجسم.',
        //     'يستخدم إيماءات أكثر.',
        //     'يمسك شيئاً بيد ويستخدم الأخرى.',
        //     'يحاول استخدام أزرار اللعب.',
        //     'يركل الكرة ويجري.',
        //     'يمشي على الدرج.',
        //     'يأكل بملعقة.'
        //   ],
        //   'tips': [
        //     {'text': 'ساعديه على تعلم الكلام.'},
        //     {'text': 'قولي أسماء الأشياء.'},
        //     {'text': 'دعيه يساعد في الأنشطة.'},
        //     {'text': 'روتين ثابت للنوم والأكل.'},
        //     {'text': 'غني أغانٍ مع حركات.'},
        //     {'text': 'سمي مشاعره.'},
        //     {'text': 'توقعي نوبات الغضب.'},
        //     {'text': 'حددي وقت الشاشة وشجعيه على اللعب.'}
        //   ],
        //   'redFlags': [
        //     'لا يستخدم جملاً من كلمتين.',
        //     'لا يعرف وظائف الأشياء.',
        //     'لا يقلد الكلمات.',
        //     'مشيه غير متزن.',
        //     'فقدان مهارات سابقة.'
        //   ]
        // },
      ];
    }
  }
}
