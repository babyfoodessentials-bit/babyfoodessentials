import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 👈 ضروري جداً

// ==========================================
// 1. شاشة الجدول الأسبوعي (WeeklyPlanView)
// ==========================================
class WeeklyPlanView extends StatefulWidget {
  final String planTitle;
  final bool isEnglish;
  final String planFilePath;

  const WeeklyPlanView({
    Key? key,
    required this.planTitle,
    required this.isEnglish,
    required this.planFilePath,
  }) : super(key: key);

  @override
  _WeeklyPlanViewState createState() => _WeeklyPlanViewState();
}

class _WeeklyPlanViewState extends State<WeeklyPlanView> {
  Map<String, dynamic>? _planData;
  bool _isLoading = true;
  Set<int> _washoutDays = {}; // لتخزين أيام الراحة
  Map<String, bool> _mealStatus = {}; // لتخزين علامة "صح"
  List<String> _bannedIngredients = []; // 👈 قائمة الممنوعات

  @override
  void initState() {
    super.initState();
    _loadBannedIngredients(); // تحميل الممنوعات عند البدء
    _loadPlanData();
  }

  // تحميل قائمة الممنوعات من ذاكرة الهاتف
  Future<void> _loadBannedIngredients() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _bannedIngredients = prefs.getStringList('allergies') ?? [];
    });
  }

  Future<void> _loadPlanData() async {
    try {
      String jsonString = await rootBundle.loadString(widget.planFilePath);
      setState(() {
        _planData = json.decode(jsonString);
        _isLoading = false;
      });
    } catch (e) {
      print("Error loading plan: $e");
      setState(() => _isLoading = false);
    }
  }

  // تم التعديل: نمرر اسم الوجبة لنعرف مما تحسس الطفل
  void _openRecipe(
      int recipeId, int currentDayNumber, String recipeTitle) async {
    try {
      String jsonString =
          await rootBundle.loadString('assets/data/recipes.json');
      var data = json.decode(jsonString);
      List<dynamic> recipes = [];
      if (data is Map<String, dynamic>) {
        recipes =
            widget.isEnglish ? (data['english'] ?? []) : (data['arabic'] ?? []);
      } else {
        recipes = data;
      }

      var target = recipes.firstWhere((item) => item['id'] == recipeId,
          orElse: () => null);

      if (target != null) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InteractiveRecipeScreen(
                recipe: target, isEnglish: widget.isEnglish),
          ),
        );

        if (result == true) {
          // إذا حدث تحسس، نرسل اسم الوجبة للحظر
          _triggerAllergyProtocol(currentDayNumber, recipeTitle);
        }
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Recipe details not found")));
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  // تفعيل البروتوكول + حفظ الممنوعات
  void _triggerAllergyProtocol(int dayNumber, String recipeTitle) async {
    final prefs = await SharedPreferences.getInstance();

    // استخراج الاسم الأساسي للمنع
    String keywordToBan = _extractIngredientName(recipeTitle);

    // إضافة للقائمة السوداء وحفظها
    if (!_bannedIngredients.contains(keywordToBan)) {
      _bannedIngredients.add(keywordToBan);
      await prefs.setStringList('allergies', _bannedIngredients);
    }

    setState(() {
      _washoutDays.add(dayNumber + 1);
      _washoutDays.add(dayNumber + 2);
    });

    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red),
                  SizedBox(width: 8),
                  Text(widget.isEnglish ? "Health Alert" : "تنبيه صحي"),
                ],
              ),
              content: Text(widget.isEnglish
                  ? "Allergy recorded for '$keywordToBan'.\n\n1. Next 2 days are REST days.\n2. Future meals containing '$keywordToBan' will be replaced automatically."
                  : "تم تسجيل حساسية من '$keywordToBan'.\n\n1. تم تحويل اليومين القادمين لراحة.\n2. سيتم استبدال أي وجبة مستقبلية تحتوي على '$keywordToBan' ببديل آمن."),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(widget.isEnglish ? "Understood" : "مفهوم",
                        style: TextStyle(color: Colors.red)))
              ],
            ));
  }

  // دالة مساعدة لاستخراج الاسم (كوسة، جزر، إلخ) من العنوان
  String _extractIngredientName(String title) {
    if (title.contains("كوسة") || title.contains("Zucchini"))
      return widget.isEnglish ? "Zucchini" : "كوسة";
    if (title.contains("جزر") || title.contains("Carrot"))
      return widget.isEnglish ? "Carrot" : "جزر";
    if (title.contains("تفاح") || title.contains("Apple"))
      return widget.isEnglish ? "Apple" : "تفاح";
    if (title.contains("شوفان") || title.contains("Oats"))
      return widget.isEnglish ? "Oats" : "شوفان";
    if (title.contains("أرز") || title.contains("Rice"))
      return widget.isEnglish ? "Rice" : "أرز";
    return title;
  }

  // دالة الذكاء: اختيار البديل المناسب
  String _getSubstitute(String allergen) {
    String key = allergen;
    if (key.contains("Zucchini") || key.contains("كوسة")) {
      return widget.isEnglish ? "Sweet Potato (Mashed)" : "بطاطس حلوة (مهروسة)";
    }
    if (key.contains("Carrot") || key.contains("جزر")) {
      return widget.isEnglish ? "Pumpkin (Mashed)" : "قرع عسلي (مهروس)";
    }
    if (key.contains("Apple") || key.contains("تفاح")) {
      return widget.isEnglish ? "Pear (Mashed)" : "كمثرى (مهروسة)";
    }
    if (key.contains("Oats") || key.contains("شوفان")) {
      return widget.isEnglish ? "Rice Cereal (Safe)" : "أرز مطحون (آمن)";
    }
    return widget.isEnglish ? "Mashed Potato" : "بطاطس مهروسة";
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text(widget.planTitle,
              style: TextStyle(fontWeight: FontWeight.bold)),
          centerTitle: true,
          backgroundColor: Colors.white,
          foregroundColor: Colors.teal,
          elevation: 0,
          // زر خفي لمسح الذاكرة (للتجربة فقط - يمكن حذفه لاحقاً)
          actions: [
            IconButton(
                icon: Icon(Icons.refresh, size: 20, color: Colors.grey),
                onPressed: () async {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear();
                  setState(() => _bannedIngredients.clear());
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Allergy memory reset")));
                })
          ],
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator(color: Colors.teal))
            : ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: (_planData!['days'] as List).length,
                itemBuilder: (context, index) {
                  return _buildDayCard(_planData!['days'][index], index);
                },
              ),
      ),
    );
  }

  Widget _buildDayCard(Map<String, dynamic> day, int dayIndex) {
    int dayNumber = day['day_number'];
    bool isWashout = _washoutDays.contains(dayNumber);
    String dayName = widget.isEnglish ? day['day_name_en'] : day['day_name_ar'];
    List meals = day['meals'];

    return Card(
      elevation: 2,
      color: isWashout ? Colors.grey[100] : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      margin: EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        initiallyExpanded: dayIndex == 0,
        leading: CircleAvatar(
          backgroundColor: isWashout ? Colors.grey : Colors.teal.shade50,
          child: Text("$dayNumber",
              style: TextStyle(
                  color: isWashout ? Colors.white : Colors.teal,
                  fontWeight: FontWeight.bold)),
        ),
        title: Text(dayName,
            style: TextStyle(
                fontWeight: FontWeight.bold, color: Colors.teal[900])),
        children: meals.asMap().entries.map((entry) {
          var meal = entry.value;
          bool isSolid = meal['type'] == 'solid';

          // 1. استخراج اسم الوجبة
          String recipeName = widget.isEnglish
              ? (isSolid ? meal['recipe_name_en'] : meal['title_en'])
              : (isSolid ? meal['recipe_name_ar'] : meal['title_ar']);

          String portion = widget.isEnglish
              ? (meal['portion_en'] ?? "")
              : (meal['portion_ar'] ?? "");

          // 👇👇👇 2. (الجزء الجديد) تحديد نوع الوجبة لعرضه كعنوان 👇👇👇
          String timeSlot = meal['time_slot'] ?? "";
          String mealLabel = "";

          if (timeSlot == 'breakfast') {
            mealLabel = widget.isEnglish ? "Breakfast: " : "الإفطار: ";
          } else if (timeSlot == 'lunch') {
            mealLabel = widget.isEnglish ? "Lunch: " : "الغداء: ";
          } else if (timeSlot == 'dinner') {
            mealLabel = widget.isEnglish ? "Dinner: " : "العشاء: ";
          } else if (timeSlot == 'morning') {
            mealLabel = widget.isEnglish ? "Morning: " : "صباحاً: ";
          }
          // 👆👆👆

          // 3. فحص الراحة (Washout)
          if (isWashout && isSolid) {
            return ListTile(
              leading: Icon(Icons.healing, color: Colors.blue[300]),
              title: Text(
                  widget.isEnglish
                      ? "Rest Day (Milk Only)"
                      : "يوم راحة (رضاعة فقط)",
                  style: TextStyle(color: Colors.grey)),
            );
          }

          // 4. فحص الحساسية والبدائل (Allergy Check)
          bool isBanned = false;
          String bannedReason = "";
          if (isSolid) {
            for (String banned in _bannedIngredients) {
              if (recipeName.contains(banned)) {
                isBanned = true;
                bannedReason = banned;
                break;
              }
            }
          }

          if (isBanned) {
            return _buildAlternativeTile(bannedReason); // عرض البديل
          }

          // 5. عرض الوجبة العادية (مع العنوان الجديد)
          String key = "${dayNumber}_${entry.key}";

          return ListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 5),
            onTap: isSolid
                ? () => _openRecipe(meal['recipe_id'], dayNumber, recipeName)
                : null,
            leading: Checkbox(
              value: _mealStatus[key] ?? false,
              activeColor: Colors.teal,
              onChanged: (v) => setState(() => _mealStatus[key] = v!),
            ),

            // 👇👇👇 هنا التغيير في طريقة العرض 👇👇👇
            title: RichText(
              text: TextSpan(
                style: TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontFamily: 'Arial'), // استخدام الخط الافتراضي
                children: [
                  TextSpan(
                      text: mealLabel, // كلمة "الإفطار:"
                      style: TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold) // تلوينها بالأخضر
                      ),
                  TextSpan(
                      text: recipeName, // اسم الوجبة
                      style: TextStyle(fontWeight: FontWeight.normal)),
                ],
              ),
            ),
            // 👆👆👆

            subtitle: portion.isNotEmpty
                ? Text(portion,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]))
                : null,
            trailing: isSolid
                ? Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                        color: Colors.teal,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black26,
                              blurRadius: 2,
                              offset: Offset(0, 1))
                        ]),
                    child: Text(
                      widget.isEnglish ? "Open" : "الوصفة",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold),
                    ),
                  )
                : Icon(Icons.local_drink, color: Colors.blue[200]),
          );
        }).toList(),
      ),
    );
  }

  // كارت "البديل الآمن" الذكي
  Widget _buildAlternativeTile(String allergen) {
    String suggestion = _getSubstitute(allergen);

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orange.shade200)),
      child: Row(
        children: [
          Icon(Icons.health_and_safety, color: Colors.orange, size: 30),
          SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.isEnglish
                    ? "Contains Allergen: $allergen"
                    : "تنبيه: يحتوي على ($allergen)",
                style: TextStyle(
                    color: Colors.orange[900],
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
              Divider(height: 10, color: Colors.orange.shade200),
              Row(
                children: [
                  Icon(Icons.check_circle_outline,
                      size: 16, color: Colors.green),
                  SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      widget.isEnglish
                          ? "Try: $suggestion"
                          : "البديل: $suggestion",
                      style: TextStyle(
                          color: Colors.green[800],
                          fontWeight: FontWeight.bold,
                          fontSize: 14),
                    ),
                  ),
                ],
              ),
            ],
          )),
        ],
      ),
    );
  }
}

// ==========================================
// 2. شاشة الوصفة التفاعلية (كما هي مع ضمان التوافق)
// ==========================================
class InteractiveRecipeScreen extends StatefulWidget {
  final Map<String, dynamic> recipe;
  final bool isEnglish;
  const InteractiveRecipeScreen(
      {required this.recipe, required this.isEnglish});

  @override
  _InteractiveRecipeScreenState createState() =>
      _InteractiveRecipeScreenState();
}

class _InteractiveRecipeScreenState extends State<InteractiveRecipeScreen> {
  @override
  Widget build(BuildContext context) {
    var r = widget.recipe;
    return Directionality(
      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 250,
              pinned: true,
              backgroundColor: Colors.white,
              flexibleSpace: FlexibleSpaceBar(
                background: Image.asset(r['image'] ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (c, e, s) => Container(
                        color: Colors.grey[200],
                        child: Icon(Icons.image, size: 50))),
              ),
              leading: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.white70, shape: BoxShape.circle),
                child: IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.pop(context)),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                          child: Text(r['title'],
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 24, fontWeight: FontWeight.bold))),
                      SizedBox(height: 20),

                      _sectionHeader(
                          widget.isEnglish ? "Ingredients" : "المكونات",
                          Icons.shopping_basket),
                      ...(r['ingredients'] as List)
                          .map((e) => Text("• $e",
                              style: TextStyle(fontSize: 16, height: 1.5)))
                          .toList(),
                      SizedBox(height: 20),
                      _sectionHeader(widget.isEnglish ? "Steps" : "الطريقة",
                          Icons.menu_book),
                      ...(r['steps'] as List)
                          .map((e) => Text("- $e",
                              style: TextStyle(fontSize: 16, height: 1.5)))
                          .toList(),

                      SizedBox(height: 40),
                      Divider(thickness: 1.5),

                      Center(
                        child: Text(
                          widget.isEnglish
                              ? "Allergy Check 🛡️"
                              : "فحص التحسس 🛡️",
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal[800]),
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        widget.isEnglish
                            ? "Did any symptoms appear after eating?"
                            : "هل ظهرت أي أعراض تحسس بعد الأكل؟",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                      ),
                      SizedBox(height: 30),

                      // الأزرار التفاعلية
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // خيار التحسس (أيقونة وجه مريض)
                          _buildIconOption(
                            icon: Icons.sick,
                            label: widget.isEnglish
                                ? "Yes, Reaction!"
                                : "نعم، تحسس!",
                            color: Colors.red,
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: Text(widget.isEnglish
                                      ? "Medical Warning"
                                      : "تحذير طبي 🚨"),
                                  content: Text(widget.isEnglish
                                      ? "Stop serving this food immediately!\nConsult a doctor if symptoms are severe (breathing issues, swelling).\n\nWe will mark the next 2 days as 'Rest Days'."
                                      : "عليكِ التوقف عن تقديم هذا الصنف فوراً!\nوراجعي الطبيب إذا كانت الأعراض خطيرة (ضيق تنفس، تورم).\n\nسنقوم بتعليق الوجبات لليومين القادمين."),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        Navigator.pop(
                                            context, true); // إرسال true للتحسس
                                      },
                                      child: Text(
                                          widget.isEnglish ? "OK" : "حسناً",
                                          style: TextStyle(color: Colors.red)),
                                    )
                                  ],
                                ),
                              );
                            },
                          ),

                          // خيار الأمان
                          _buildIconOption(
                            icon: Icons.sentiment_very_satisfied_rounded,
                            label: widget.isEnglish
                                ? "No, All Good"
                                : "لا، الوضع تمام",
                            color: Colors.green,
                            onTap: () {
                              Navigator.pop(context, false);
                            },
                          ),
                        ],
                      ),
                      SizedBox(height: 30),
                    ],
                  ),
                )
              ]),
            )
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(children: [
        Icon(icon, color: Colors.teal),
        SizedBox(width: 8),
        Text(title, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold))
      ]),
    );
  }

  Widget _buildIconOption(
      {required IconData icon,
      required String label,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 3),
            ),
            child: Icon(icon, size: 50, color: color),
          ),
          SizedBox(height: 10),
          Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: color, fontSize: 16)),
        ],
      ),
    );
  }
}
