import 'package:baby_food_essentials/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

class SubscriptionScreen extends StatefulWidget {
  final bool isEnglish;
  const SubscriptionScreen({Key? key, required this.isEnglish})
      : super(key: key);

  @override
  _SubscriptionScreenState createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  int _selectedIndex = 2;
  bool _isLoading = false;
  bool _isRestoring = false;
  bool _isClosing = false;
  List<Package> _packages = [];

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  // جلب الأسعار الحقيقية من RevenueCat
  Future<void> _loadPackages() async {
    try {
      Offerings offerings = await Purchases.getOfferings();
      if (offerings.current != null &&
          offerings.current!.availablePackages.isNotEmpty) {
        setState(() {
          _packages = offerings.current!.availablePackages;
        });
      }
    } catch (e) {
      // هيستخدم الأسعار الاحتياطية لو فيه مشكلة
    }
  }

 String _getPrice(int index) {
  final packages = [offerings_monthly, offerings_twoMonth, offerings_threeMonth];
  // 2. التحقق من أن القائمة ليست فارغة وأن العرض المطلوب موجود
  if (_packages.isNotEmpty && index < packages.length) {
    final selectedPackage = packages[index];
    if (selectedPackage != null) {
      return selectedPackage.storeProduct.priceString;
    }
  }
  // 3. البديل الأفضل: إرجاع نص فارغ أو علامة انتظار بدلاً من سعر خاطئ
  return "..."; 
}

  Package? get offerings_monthly {
    try {
      return _packages.firstWhere((p) => p.packageType == PackageType.monthly);
    } catch (_) {
      return null;
    }
  }

  Package? get offerings_twoMonth {
    try {
      return _packages
          .firstWhere((p) => p.packageType == PackageType.twoMonth);
    } catch (_) {
      return null;
    }
  }

  Package? get offerings_threeMonth {
    try {
      return _packages
          .firstWhere((p) => p.packageType == PackageType.threeMonth);
    } catch (_) {
      return null;
    }
  }

  // ==========================================
  // زر الإغلاق — الإصلاح الرئيسي للشاشة السوداء
  // ==========================================
  Future<void> _handleClose() async {
    setState(() => _isClosing = true);
    try {
      CustomerInfo info = await Purchases.getCustomerInfo();
      bool isSubscribed =
          info.entitlements.all["babyfood essentials Pro"]?.isActive == true;

      if (!mounted) return;

      if (isSubscribed) {
        // عنده اشتراك — روحه للتطبيق
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => MainAppShell(isEnglish: widget.isEnglish),
          ),
          (route) => false,
        );
      } else {
        // مش مشترك — لو في stack ارجع، لو لأ أغلق التطبيق
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          SystemNavigator.pop();
        }
      }
    } catch (e) {
      if (!mounted) return;
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      } else {
        SystemNavigator.pop();
      }
    } finally {
      if (mounted) setState(() => _isClosing = false);
    }
  }

  Future<void> _processPayment() async {
    setState(() => _isLoading = true);

    try {
      Offerings offerings = await Purchases.getOfferings();

      if (offerings.current != null &&
          offerings.current!.availablePackages.isNotEmpty) {
        Package? packageToBuy;

        if (_selectedIndex == 0) {
          packageToBuy = offerings.current!.monthly;
        } else if (_selectedIndex == 1) {
          packageToBuy = offerings.current!.twoMonth;
        } else {
          packageToBuy = offerings.current!.threeMonth;
        }

        if (packageToBuy != null) {
          PurchaseResult result =
              await Purchases.purchasePackage(packageToBuy);
          CustomerInfo customerInfo = result.customerInfo;

          if (customerInfo.entitlements.all["babyfood essentials Pro"]
                  ?.isActive ==
              true) {
            if (mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      MainAppShell(isEnglish: widget.isEnglish),
                ),
                (route) => false,
              );
            }
          } else {
            _showSnackBar(
              widget.isEnglish
                  ? "Subscription error, please try again"
                  : "خطأ في الاشتراك، حاول مرة أخرى",
              Colors.orange,
            );
          }
        } else {
          _showSnackBar(
            widget.isEnglish ? "Package not found" : "الباقة غير متوفرة",
            Colors.orange,
          );
        }
      } else {
        _showSnackBar(
          widget.isEnglish ? "No offers available" : "لا توجد عروض",
          Colors.orange,
        );
      }
    } catch (e) {
      if (mounted) {
        if (!e.toString().contains("1") &&
            !e.toString().contains("userCancelled")) {
          _showSnackBar(
            widget.isEnglish ? "Error: $e" : "حدث خطأ: $e",
            Colors.red,
          );
        }
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // استعادة الاشتراك لو المستخدم غيّر موبايل
  Future<void> _restorePurchases() async {
    setState(() => _isRestoring = true);
    try {
      CustomerInfo customerInfo = await Purchases.restorePurchases();
      if (customerInfo.entitlements.all["babyfood essentials Pro"]?.isActive ==
          true) {
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => MainAppShell(isEnglish: widget.isEnglish),
            ),
            (route) => false,
          );
        }
      } else {
        _showSnackBar(
          widget.isEnglish
              ? "No active subscription found"
              : "لا يوجد اشتراك فعال",
          Colors.orange,
        );
      }
    } catch (e) {
      _showSnackBar(
        widget.isEnglish ? "Restore failed" : "فشل الاستعادة",
        Colors.red,
      );
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> plans = widget.isEnglish
        ? [
            {
              'title': '1 Month',
              'price': _getPrice(0),
              'desc': 'Billed monthly',
              'save': ''
            },
            {
              'title': '2 Months',
              'price': _getPrice(1),
              'desc': 'Billed every 2 months',
              'save': 'Save 16.7%%'
            },
            {
              'title': '3 Months',
              'price': _getPrice(2),
              'desc': 'Billed quarterly',
              'save': '27.8% (Best Value 🔥)'
            },
          ]
        : [
            {
              'title': 'شهر واحد',
              'price': _getPrice(0),
              'desc': 'يجدد شهرياً',
              'save': ''
            },
            {
              'title': 'شهران',
              'price': _getPrice(1),
              'desc': 'يجدد كل شهرين',
              'save': 'وفر ١٠٪'
            },
            {
              'title': '٣ شهور',
              'price': _getPrice(2),
              'desc': 'يجدد كل ٣ شهور',
              'save': 'الأكثر توفيراً 🔥'
            },
          ];

    return Directionality(
      textDirection: widget.isEnglish ? TextDirection.ltr : TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: _isClosing
              ? const Padding(
                  padding: EdgeInsets.all(14.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.grey, strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: Icon(Icons.close, color: Colors.grey[800]),
                  onPressed: _handleClose,
                ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 10),
                Icon(Icons.workspace_premium,
                    size: 60, color: Colors.amber[700]),
                const SizedBox(height: 15),
                Text(
                  widget.isEnglish
                      ? "Unlock Full Access"
                      : "احصل على المميزات الكاملة",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.isEnglish
                      ? "Get unlimited recipes, meal plans & expert tips."
                      : "احصل على وصفات غير محدودة، وجبات، ونصائح الخبراء.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: ListView.separated(
                    itemCount: plans.length,
                    separatorBuilder: (c, i) => const SizedBox(height: 15),
                    itemBuilder: (context, index) =>
                        _buildPlanCard(plans[index], index),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _processPayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      disabledBackgroundColor: Colors.teal.shade200,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15)),
                      elevation: 5,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 25,
                            width: 25,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 3),
                          )
                        : Text(
                            widget.isEnglish ? "Subscribe Now" : "اشترك الآن",
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                // زر استعادة الاشتراك
                TextButton(
                  onPressed: _isRestoring ? null : _restorePurchases,
                  child: _isRestoring
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.teal, strokeWidth: 2),
                        )
                      : Text(
                          widget.isEnglish
                              ? "Restore Purchase"
                              : "استعادة الاشتراك",
                          style: const TextStyle(
                              color: Colors.teal, fontSize: 14),
                        ),
                ),
                Text(
                  widget.isEnglish
                      ? "Terms of Service & Privacy Policy"
                      : "شروط الخدمة وسياسة الخصوصية",
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard(Map<String, dynamic> plan, int index) {
    bool isSelected = _selectedIndex == index;
    Color borderColor = isSelected ? Colors.teal : Colors.grey.shade300;
    double borderWidth = isSelected ? 2.5 : 1.0;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected ? Colors.teal.withOpacity(0.05) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: borderWidth),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: isSelected ? Colors.teal : Colors.grey,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plan['title'],
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        plan['desc'],
                        style:
                            TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Text(
                  plan['price'],
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal[800]),
                ),
              ],
            ),
          ),
          if (plan['save'] != '')
            Positioned(
              top: -10,
              right: widget.isEnglish ? 20 : null,
              left: widget.isEnglish ? null : 20,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber[700],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  plan['save'],
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),
        ],
      ),
    );
  }
}