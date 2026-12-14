// استبدلي dr_kitchen بالاسم الجديد الذي اخترتيه في ملف الـ yaml
import 'package:baby_food_essentials/recipes.dart';
import 'package:flutter/material.dart';
// (إذا ظهر خط أحمر، امسحي السطر واكتبي import 'recipe واختاري الملف من القائمة المقترحة)

class RecipeSearchDelegate extends SearchDelegate {
  final List<dynamic> allRecipes;
  final bool isEnglish;

  RecipeSearchDelegate(this.allRecipes, this.isEnglish);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return buildSuggestions(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final List<dynamic> filteredRecipes = allRecipes.where((recipe) {
      final String title = recipe['title'] ?? '';
      final String searchLower = query.toLowerCase();
      return title.toLowerCase().contains(searchLower);
    }).toList();

    return ListView.builder(
      itemCount: filteredRecipes.length,
      itemBuilder: (context, index) {
        var recipe = filteredRecipes[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundImage: AssetImage(recipe['image']),
            backgroundColor: Colors.teal.shade100,
          ),
          title: Text(recipe['title']),

          // 👇👇👇 2. هنا التعديل المهم لتشغيل الضغط 👇👇👇
          onTap: () {
            // كود الانتقال لصفحة التفاصيل
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => RecipeDetailScreen(
                  recipe: recipe, // نمرر بيانات الوصفة التي تم ضغطها
                  isEnglish: isEnglish, // نمرر اللغة
                ),
              ),
            );
          },
          // 👆👆👆
        );
      },
    );
  }
}
