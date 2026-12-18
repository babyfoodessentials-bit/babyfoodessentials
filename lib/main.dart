import 'package:baby_food_essentials/articles_view.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'subscription.dart';
import 'recipes.dart';
import 'dart:io';
import 'growth.dart';
import 'meal_plans_view.dart';
import 'update_checker.dart'; // ✅ import جديد
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb) {
    await Purchases.setLogLevel(LogLevel.debug);

    PurchasesConfiguration? configuration;
    if (defaultTargetPlatform == TargetPlatform.android) {
      configuration =
          PurchasesConfiguration("goog_JogrtYhPGtDmJEoLASCndFhsJvj");
    } else if (defaultTargetPlatform == TargetPlatform.iOS) {
      configuration =
          PurchasesConfiguration("appl_HxgnJeovZaUDHkGZvILsjdatJVL");
    }

    if (configuration != null) {
      await Purchases.configure(configuration);
    }
  }

  runApp(DrRehamApp());
}

class DrRehamApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'babyfood essentials',
      theme: ThemeData(
        textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
        fontFamily: 'Arial',
        primaryColor: Colors.teal,
        colorScheme:
            ColorScheme.fromSwatch(primarySwatch: Colors.teal).copyWith(
          secondary: Colors.tealAccent,
        ),
        scaffoldBackgroundColor: Colors.grey[50],
        useMaterial3: false,
      ),
      home: StartupRouter(),
    );
  }
}

// ==========================================
// شاشة البداية — بتحدد فين يروح المستخدم
// ==========================================
class StartupRouter extends StatefulWidget {
  @override
  _StartupRouterState createState() => _StartupRouterState();
}

class _StartupRouterState extends State<StartupRouter> {
  @override
  void initState() {
    super.initState();
    _route();
  }

  Future<void> _route() async {
    final prefs = await SharedPreferences.getInstance();
    final bool seenOnboarding = prefs.getBool('seen_onboarding') ?? false;
    final bool? savedIsEnglishNullable = prefs.getBool('is_english');
    final bool languageSelected = savedIsEnglishNullable != null;
    final bool savedIsEnglish = savedIsEnglishNullable ?? true;

    if (!languageSelected) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LanguageScreen()),
      );
      return;
    }

    try {
      CustomerInfo customerInfo = await Purchases.getCustomerInfo();
      bool isSubscribed =
          customerInfo.entitlements.all["babyfood essentials Pro"]?.isActive ==
              true;

      if (!mounted) return;

      if (!seenOnboarding) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => OnboardingScreen(isEnglish: savedIsEnglish)),
        );
      } else if (isSubscribed) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => MainAppShell(isEnglish: savedIsEnglish)),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => OnboardingScreen(isEnglish: savedIsEnglish)),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (_) => OnboardingScreen(isEnglish: savedIsEnglish)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: CircularProgressIndicator(color: Colors.teal),
      ),
    );
  }
}

// ==========================================
// ويدجت الخلفية
// ==========================================
class BrandBackground extends StatelessWidget {
  final Widget child;
  const BrandBackground({required this.child});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
            Colors.white,
            Color(0xFFE0F2F1),
            Colors.teal.withOpacity(0.1)
          ],
              stops: [
            0.0,
            0.7,
            1.0
          ])),
      child: child,
    );
  }
}

// ==========================================
// شاشة اللغة
// ==========================================
class LanguageScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BrandBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 2),
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.teal.withOpacity(0.15),
                        blurRadius: 20,
                        spreadRadius: 5,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: CircleAvatar(
                    radius: 80,
                    backgroundColor: Colors.grey[50],
                    backgroundImage:
                        const AssetImage('assets/images/avatar_mother.webp'),
                  ),
                ),
                const SizedBox(height: 40),
                Text(
                  "Welcome / أهلاً بك",
                  style: GoogleFonts.cairo(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal[800],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Choose your preferred language\nاختر اللغة المفضلة للمتابعة",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const Spacer(flex: 1),
                _buildLanguageButton(
                  context,
                  label: "العربية",
                  icon: Icons.language,
                  isPrimary: true,
                  isEnglish: false,
                ),
                const SizedBox(height: 15),
                _buildLanguageButton(
                  context,
                  label: "English",
                  icon: Icons.language,
                  isPrimary: false,
                  isEnglish: true,
                ),
                const Spacer(flex: 2),
                Text(
                  "Dr. Reham Emam App © 2026",
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    color: Colors.grey[400],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageButton(
    BuildContext context, {
    required String label,
    required IconData icon,
    required bool isPrimary,
    required bool isEnglish,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton(
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool('is_english', isEnglish);

          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => OnboardingScreen(isEnglish: isEnglish)),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? Colors.teal : Colors.white,
          foregroundColor: isPrimary ? Colors.white : Colors.teal,
          elevation: isPrimary ? 5 : 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
            side: isPrimary
                ? BorderSide.none
                : const BorderSide(color: Colors.teal, width: 1.5),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: GoogleFonts.cairo(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (!isPrimary) ...[
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ]
          ],
        ),
      ),
    );
  }
}

// ==========================================
// شاشة الـ Onboarding
// ==========================================
class AppData {
  static List<Map<String, String>> getOnboardingData(bool isEnglish) {
    return isEnglish
        ? [
            {
              'title': 'Growth Tracker',
              'desc': 'Monitor weight & height based on WHO standards.',
              'image': 'assets/images/on_en_1.webp'
            },
            {
              'title': 'Meal Plans',
              'desc': 'Monthly meal plans for every age stage.',
              'image': 'assets/images/on_en_2.webp'
            },
            {
              'title': 'Recipe Library',
              'desc': 'Healthy recipes prepared under medical supervision.',
              'image': 'assets/images/on_en_3.webp'
            },
            {
              'title': 'Child Milestones',
              'desc': 'Track motor and mental development steps.',
              'image': 'assets/images/on_en_4.webp'
            },
          ]
        : [
            {
              'title': 'تتبع النمو',
              'desc':
                  'راقبي الوزن والطول بمعايير منظمة الصحة العالمية لضمان نمو سليم.',
              'image': 'assets/images/on_ar_1.webp'
            },
            {
              'title': 'جداول التغذية',
              'desc': 'خطط وجبات شهرية مدروسة لكل مرحلة عمرية.',
              'image': 'assets/images/on_ar_2.webp'
            },
            {
              'title': 'مكتبة الوصفات',
              'desc': 'وصفات صحية وطبيعية محضرة بإشراف طبي.',
              'image': 'assets/images/on_ar_3.webp'
            },
            {
              'title': 'تطورات الطفل',
              'desc': 'تابعي خطوات التطور الحركي والذهني شهراً بشهر.',
              'image': 'assets/images/on_ar_4.webp'
            },
          ];
  }
}

class OnboardingScreen extends StatefulWidget {
  final bool isEnglish;
  const OnboardingScreen({Key? key, required this.isEnglish}) : super(key: key);

  @override
  _OnboardingScreenState createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentIndex = 0;
  List<Map<String, String>> contents = [];

  @override
  void initState() {
    super.initState();
    contents = AppData.getOnboardingData(widget.isEnglish);
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: PageView.builder(
                  controller: _controller,
                  onPageChanged: (index) =>
                      setState(() => _currentIndex = index),
                  itemCount: contents.length,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Image.asset(
                        contents[index]["image"]!,
                        fit: BoxFit.contain,
                      ),
                    );
                  },
                ),
              ),
              Expanded(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          contents.length,
                          (index) => buildDot(index, context),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            contents[_currentIndex]["title"]!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.teal[800],
                            ),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            contents[_currentIndex]["desc"]!,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (_currentIndex == contents.length - 1) {
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setBool('seen_onboarding', true);

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => SubscriptionScreen(
                                      isEnglish: widget.isEnglish),
                                ),
                              );
                            } else {
                              _controller.nextPage(
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeIn,
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            elevation: 5,
                          ),
                          child: Text(
                            _currentIndex == contents.length - 1
                                ? (widget.isEnglish
                                    ? "Get Started"
                                    : "ابدأ الآن")
                                : (widget.isEnglish ? "Next" : "التالي"),
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDot(int index, BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 10,
      width: _currentIndex == index ? 25 : 10,
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _currentIndex == index ? Colors.teal : Colors.grey[300],
      ),
    );
  }
}

// ==========================================
// Main App Shell
// ==========================================
class MainAppShell extends StatefulWidget {
  final bool isEnglish;
  const MainAppShell({required this.isEnglish});

  @override
  _MainAppShellState createState() => _MainAppShellState();
}

class _MainAppShellState extends State<MainAppShell> {
  int _currentIndex = 0;
  final GlobalKey<NavigatorState> _homeNavigatorKey =
      GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    // ✅ تشغيل مراقب التحديثات بعد 5 ثواني
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        UpdateChecker().listenToConnection(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: WillPopScope(
        onWillPop: () async {
          if (_currentIndex == 0 &&
              _homeNavigatorKey.currentState != null &&
              _homeNavigatorKey.currentState!.canPop()) {
            _homeNavigatorKey.currentState!.pop();
            return false;
          }
          return true;
        },
        child: Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: [
              Navigator(
                key: _homeNavigatorKey,
                onGenerateRoute: (routeSettings) {
                  return MaterialPageRoute(
                    builder: (context) =>
                        HomeTabContent(isEnglish: widget.isEnglish),
                  );
                },
              ),
              GrowthView(
                key: const PageStorageKey('tracker'),
                isEnglish: widget.isEnglish,
                initialIndex: 0,
              ),
              GrowthView(
                key: const PageStorageKey('milestones'),
                isEnglish: widget.isEnglish,
                initialIndex: 1,
              ),
            ],
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              if (index == 0 && _currentIndex == 0) {
                _homeNavigatorKey.currentState!
                    .popUntil((route) => route.isFirst);
              }
              setState(() => _currentIndex = index);
            },
            selectedItemColor: Colors.teal,
            type: BottomNavigationBarType.fixed,
            items: [
              BottomNavigationBarItem(
                  icon: Icon(Icons.home),
                  label: widget.isEnglish ? "Content" : "المحتوى"),
              BottomNavigationBarItem(
                  icon: Icon(Icons.show_chart),
                  label: widget.isEnglish ? "Growth" : "تتبع النمو"),
              BottomNavigationBarItem(
                  icon: Icon(Icons.child_care),
                  label: widget.isEnglish ? "Milestones" : "تطور الطفل")
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// Home Tab Content
// ==========================================
class HomeTabContent extends StatefulWidget {
  final bool isEnglish;
  const HomeTabContent({required this.isEnglish});

  @override
  _HomeTabContentState createState() => _HomeTabContentState();
}

class _HomeTabContentState extends State<HomeTabContent> {
  final Color primaryColor = const Color(0xFF00BFA6);
  final Color backgroundColor = const Color(0xFFFDFDFD);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 30, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.isEnglish ? "Hello with" : "مرحبا بك مع",
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        widget.isEnglish ? "Dr. Reham 👋" : "د. ريهام إمام 👋",
                        style: GoogleFonts.cairo(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          height: 1.2,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: primaryColor.withOpacity(0.2), width: 1),
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      backgroundImage:
                          const AssetImage('assets/images/avatar_mother.webp'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Row(
                children: [
                  Container(
                    width: 5,
                    height: 25,
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.isEnglish ? "Our Services" : "خدماتنا المميزة",
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                  childAspectRatio: 0.8,
                  physics: const BouncingScrollPhysics(),
                  children: [
                    _buildServiceCard(
                      title: widget.isEnglish
                          ? "Recipe Library"
                          : "مكتبة الوصفات",
                      subtitle:
                          widget.isEnglish ? "Healthy meals" : "وصفات صحية",
                      imagePath: 'assets/images/icon_recipe_library.webp',
                      accentColor: Colors.orangeAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                RecipesView(isEnglish: widget.isEnglish)),
                      ),
                    ),
                    _buildServiceCard(
                      title: widget.isEnglish ? "Meal Plans" : "جداول غذائية",
                      subtitle:
                          widget.isEnglish ? "Weekly plans" : "خطط أسبوعية",
                      imagePath: 'assets/images/icon_meal_plans.webp',
                      accentColor: const Color(0xFFb3c282),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                MealPlansView(isEnglish: widget.isEnglish)),
                      ),
                    ),
                    _buildServiceCard(
                      title:
                          widget.isEnglish ? "Growth Tracker" : "تتبع النمو",
                      subtitle: widget.isEnglish
                          ? "Check progress"
                          : "سجل القياسات",
                      imagePath: 'assets/images/icon_growth.webp',
                      accentColor: Colors.blueAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => GrowthView(
                                isEnglish: widget.isEnglish, initialIndex: 0)),
                      ),
                    ),
                    _buildServiceCard(
                      title: widget.isEnglish ? "Milestones" : "تطور الطفل",
                      subtitle: widget.isEnglish
                          ? "Skills & Steps"
                          : "مهارات النمو",
                      imagePath: 'assets/images/icon_milestones.webp',
                      accentColor: Colors.pinkAccent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => GrowthView(
                                isEnglish: widget.isEnglish, initialIndex: 1)),
                      ),
                    ),
                    _buildServiceCard(
                      title: widget.isEnglish ? "Medical Tips" : "مقالات طبية",
                      subtitle: widget.isEnglish
                          ? "For mom & baby"
                          : "نصائح للأم",
                      imagePath: 'assets/images/icon_medical.webp',
                      accentColor: Colors.teal,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                ArticlesView(isEnglish: widget.isEnglish)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard({
    required String title,
    required String subtitle,
    required String imagePath,
    required Color accentColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(15.0),
                child: Image.asset(imagePath, fit: BoxFit.contain),
              ),
            ),
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.25),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.cairo(
                      fontSize: 11,
                      color: Colors.black54,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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