import 'search_delegate.dart';
import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

// ==========================================
// شاشة مكتبة الوصفات (متعددة الاختيارات)
// ==========================================
class RecipesView extends StatefulWidget {
  final bool isEnglish;
  const RecipesView({required this.isEnglish});

  @override
  _RecipesViewState createState() => _RecipesViewState();
}

class _RecipesViewState extends State<RecipesView> {
  List<dynamic> _allRecipes = [];
  List<dynamic> _filteredRecipes = [];

  List<String> _selectedFilters = [];
  bool _isLoading = true;

  final List<String> _filtersAr = [
    "4-6 شهور",
    "6-9 شهور",
    "9-12 شهر",
    "إفطار",
    "غداء",
    "عشاء",
    "خالي من الحليب",
    "خالي من الجلوتين",
    "مناسب للإمساك",
    "مناسب للإسهال",
    "لفترة المرض",
    "للتسنين",
    "زيادة الوزن",
    "غني بالحديد",
    "غني بالكالسيوم",
    "زيادة الذكاء والتركيز",
    "يقوي المناعة",
  ];

  final List<String> _filtersEn = [
    "4-6 Months",
    "6-9 Months",
    "9-12 Months",
    "Breakfast",
    "Lunch",
    "Dinner",
    "Dairy-Free",
    "Gluten Free",
    "Constipation Relief",
    "Diarrhea Relief",
    "Sick Days",
    "Teething",
    "Weight Gain",
    "Iron Rich",
    "Calcium Rich",
    "Brain Boost",
    "Immunity Boost",
  ];

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    try {
      final String response =
          await rootBundle.loadString('assets/data/recipes.json');
      final Map<String, dynamic> data = json.decode(response);
      setState(() {
        _allRecipes =
            widget.isEnglish ? (data['english'] ?? []) : (data['arabic'] ?? []);
        _filteredRecipes = _allRecipes;
        _isLoading = false;
      });
    } catch (e) {
      print("Error: $e");
      setState(() => _isLoading = false);
    }
  }

  void _applyFilters() {
    setState(() {
      if (_selectedFilters.isEmpty) {
        _filteredRecipes = _allRecipes;
      } else {
        _filteredRecipes = _allRecipes.where((recipe) {
          final List<dynamic> recipeTags = recipe['tags'] ?? [];
          return _selectedFilters.every((filter) {
            String searchTag = filter.toLowerCase().trim();
            return recipeTags
                .any((t) => t.toString().toLowerCase().trim() == searchTag);
          });
        }).toList();
      }
    });
  }

  void _showMultiSelectDialog() async {
    final List<String> currentFilters =
        widget.isEnglish ? _filtersEn : _filtersAr;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text(
                widget.isEnglish ? "Select Filters" : "اختر التصنيفات",
                style: TextStyle(color: Colors.teal),
              ),
              content: Container(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: currentFilters.length,
                  itemBuilder: (context, index) {
                    final filter = currentFilters[index];
                    final isSelected = _selectedFilters.contains(filter);

                    return ListTile(
                      onTap: () {
                        setStateDialog(() {
                          if (isSelected) {
                            _selectedFilters.remove(filter);
                          } else {
                            _selectedFilters.add(filter);
                          }
                        });
                        this.setState(() {
                          _applyFilters();
                        });
                      },
                      leading: isSelected
                          ? Icon(Icons.check_box, color: Colors.teal)
                          : Icon(Icons.check_box_outline_blank,
                              color: Colors.grey),
                      title: Text(
                        filter,
                        style: TextStyle(
                          color: isSelected ? Colors.teal : Colors.black87,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      trailing: isSelected
                          ? IconButton(
                              icon: Icon(Icons.close, color: Colors.red),
                              onPressed: () {
                                setStateDialog(() {
                                  _selectedFilters.remove(filter);
                                });
                                this.setState(() {
                                  _applyFilters();
                                });
                              },
                            )
                          : null,
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    setStateDialog(() {
                      _selectedFilters.clear();
                    });
                    this.setState(() {
                      _applyFilters();
                    });
                  },
                  child: Text(
                    widget.isEnglish ? "Clear All" : "مسح الكل",
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    widget.isEnglish ? "Done" : "تم",
                    style: TextStyle(
                        color: Colors.teal, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          title: Text(
            widget.isEnglish ? "Recipe Library" : "مكتبة الوصفات",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          backgroundColor: Colors.white,
          elevation: 0,
          foregroundColor: Colors.teal,
          actions: [
            IconButton(
              icon: Icon(Icons.search),
              onPressed: () {
                showSearch(
                  context: context,
                  delegate: RecipeSearchDelegate(_allRecipes, widget.isEnglish),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            GestureDetector(
              onTap: _showMultiSelectDialog,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 15),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.shade200),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                        offset: Offset(0, 2))
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.filter_list_alt, color: Colors.teal),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _selectedFilters.isEmpty
                            ? (widget.isEnglish
                                ? "Select Filters (All)"
                                : "اختر التصنيفات (الكل)")
                            : _selectedFilters.join(" , "),
                        style: TextStyle(
                          color: _selectedFilters.isEmpty
                              ? Colors.grey
                              : Colors.teal[800],
                          fontWeight: FontWeight.bold,
                          overflow: TextOverflow.ellipsis,
                        ),
                        maxLines: 1,
                      ),
                    ),
                    Icon(Icons.arrow_drop_down, color: Colors.teal),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _isLoading
                  ? Center(child: CircularProgressIndicator(color: Colors.teal))
                  : _filteredRecipes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off,
                                  size: 60, color: Colors.grey[300]),
                              SizedBox(height: 10),
                              Text(
                                widget.isEnglish
                                    ? "No recipes match your filters"
                                    : "لا توجد وصفات تطابق اختياراتك",
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: GridView.builder(
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.8,
                              crossAxisSpacing: 15,
                              mainAxisSpacing: 15,
                            ),
                            itemCount: _filteredRecipes.length,
                            itemBuilder: (context, index) {
                              final recipe = _filteredRecipes[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => RecipeDetailScreen(
                                        recipe: recipe,
                                        isEnglish: widget.isEnglish,
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.1),
                                        blurRadius: 8,
                                        offset: Offset(0, 4),
                                      )
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.vertical(
                                              top: Radius.circular(20)),
                                          child: Image.asset(
                                            recipe['image'] ??
                                                'assets/images/placeholder.png',
                                            fit: BoxFit.cover,
                                            errorBuilder: (c, o, s) =>
                                                Container(
                                              color: Colors.grey[200],
                                              child: Icon(Icons.restaurant,
                                                  color: Colors.grey, size: 40),
                                            ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: 1,
                                        child: Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Center(
                                            child: Text(
                                              recipe['title'] ?? "",
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors.black87,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// صفحة التفاصيل (تصميم احترافي UI/UX)
// ==========================================
class RecipeDetailScreen extends StatelessWidget {
  final Map<String, dynamic> recipe;
  final bool isEnglish;

  const RecipeDetailScreen({required this.recipe, required this.isEnglish});

  @override
  Widget build(BuildContext context) {
    Color mainColor = Colors.teal;

    return Directionality(
      textDirection: isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 320,
              pinned: true,
              backgroundColor: mainColor,
              leading: Container(
                margin: EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Colors.black26, blurRadius: 4)
                    ]),
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.black87),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              flexibleSpace: FlexibleSpaceBar(
                background: Image.asset(
                  recipe['image'] ?? 'assets/images/placeholder.png',
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (c, o, s) => Container(
                    color: Colors.grey[200],
                    child: Center(
                        child: Icon(Icons.broken_image,
                            size: 50, color: Colors.grey)),
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildListDelegate([
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 25.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        recipe['title'] ?? "",
                        style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                      SizedBox(height: 15),
                      if (recipe['tags'] != null)
                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
                          children: (recipe['tags'] as List).map((tag) {
                            return Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.teal.shade50,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.teal.shade100),
                              ),
                              child: Text(
                                tag.toString(),
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.teal.shade900,
                                    fontWeight: FontWeight.w600),
                              ),
                            );
                          }).toList(),
                        ),
                      SizedBox(height: 25),
                      Divider(thickness: 1, color: Colors.grey[200]),
                      SizedBox(height: 25),

                      // 1. المكونات
                      _buildSectionTitle(isEnglish ? "Ingredients" : "المكونات",
                          Icons.shopping_basket),
                      SizedBox(height: 10),
                      if (recipe['ingredients'] != null)
                        ...(recipe['ingredients'] as List).map((item) =>
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Icon(Icons.circle,
                                        size: 8, color: mainColor),
                                  ),
                                  SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      item.toString(),
                                      style: TextStyle(
                                          fontSize: 16,
                                          height: 1.5,
                                          color: Colors.grey[800]),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                      SizedBox(height: 25),

                      // 2. الأدوات
                      if (recipe['tools'] != null) ...[
                        _buildSectionTitle(
                            isEnglish ? "Tools Needed" : "الأدوات المطلوبة",
                            Icons.kitchen),
                        SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: (recipe['tools'] as List)
                              .map((tool) => Chip(
                                    avatar: Icon(Icons.check,
                                        size: 16, color: Colors.white),
                                    label: Text(tool.toString(),
                                        style: TextStyle(color: Colors.white)),
                                    backgroundColor: Colors.brown[300],
                                  ))
                              .toList(),
                        ),
                        SizedBox(height: 25),
                      ],

                      // 3. طريقة التحضير
                      _buildSectionTitle(
                          isEnglish ? "Preparation" : "طريقة التحضير",
                          Icons.menu_book),
                      SizedBox(height: 10),
                      if (recipe['steps'] != null)
                        ...(recipe['steps'] as List)
                            .asMap()
                            .entries
                            .map((entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 15.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                            color: mainColor,
                                            shape: BoxShape.circle),
                                        child: Center(
                                            child: Text("${entry.key + 1}",
                                                style: TextStyle(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.bold))),
                                      ),
                                      SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          entry.value.toString(),
                                          style: TextStyle(
                                              fontSize: 16,
                                              height: 1.6,
                                              color: Colors.black87),
                                        ),
                                      ),
                                    ],
                                  ),
                                )),
                      SizedBox(height: 25),

                      // 4. الفوائد
                      if (recipe['benefits'] != null)
                        Container(
                          padding: EdgeInsets.all(15),
                          decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.shade200)),
                          child: Row(
                            children: [
                              Icon(Icons.lightbulb,
                                  color: Colors.amber[800], size: 28),
                              SizedBox(width: 15),
                              Expanded(
                                child: Text(
                                  recipe['benefits'],
                                  style: TextStyle(
                                      color: Colors.amber[900],
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14),
                                ),
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 25),

                      // 5. 👇👇👇 قسم الملاحظات (جديد - قبل الحفظ) 👇👇👇
                      if (recipe['notes'] != null) ...[
                        _buildSectionTitle(
                            isEnglish ? "Notes" : "ملاحظات", Icons.description),
                        SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.indigo.shade50, // لون مميز للملاحظات
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.indigo.shade100),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.info,
                                  size: 20, color: Colors.indigo.shade400),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  recipe['notes'].toString(),
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.indigo.shade900,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 25),
                      ],
                      // 👆👆👆

                      // 6. 👇👇👇 قسم الحفظ والتخزين (في الأخير) 👇👇👇
                      if (recipe['storage'] != null) ...[
                        _buildSectionTitle(
                            isEnglish ? "Storage" : "طريقة الحفظ",
                            Icons.shelves),
                        SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey[50],
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(color: Colors.blueGrey[100]!),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.ac_unit, // أيقونة معبرة أكثر عن الحفظ
                                  size: 20,
                                  color: Colors.blueGrey),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  recipe['storage'].toString(),
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: Colors.blueGrey[900],
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // مسافة أخيرة كبيرة
                        SizedBox(height: 50),
                      ],
                      // 👆👆👆
                    ],
                  ),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.teal, size: 24),
        SizedBox(width: 8),
        Text(title,
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87)),
      ],
    );
  }
}
