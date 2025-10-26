import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/language_provider.dart';
import '../services/api_service.dart';

class MobileDrawer extends StatefulWidget {
  const MobileDrawer({super.key});

  @override
  State<MobileDrawer> createState() => _MobileDrawerState();
}

class _MobileDrawerState extends State<MobileDrawer> {
  Map<int, bool> expandedItems = {};

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final apiService = Provider.of<ApiService>(context, listen: false);
    final screenHeight = MediaQuery.of(context).size.height;

    return Directionality(
      textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        height: screenHeight * 0.9,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Drawer handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xff009999).withOpacity(0.05),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff009999), Color(0xFF2BA9C6)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.directions_car,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          langProvider.getText('PISHRO GAM KHODRO', 'پیشرو گام خودرو'),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF686869),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.phone, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              langProvider.getText('+1 234 567 8900', '021-12345678'),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    color: Colors.grey[600],
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            // Top action buttons
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => langProvider.toggleLanguage(),
                      icon: const Icon(Icons.language, size: 18),
                      label: Text(
                        langProvider.languageCode == 'en' ? 'فارسی' : 'English',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xff009999),
                        side: const BorderSide(color: Color(0xff009999)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _showSearchDialog(context, langProvider);
                      },
                      icon: const Icon(Icons.search, size: 18),
                      label: Text(langProvider.getText('Search', 'جستجو')),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF686869),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Menu items
            Expanded(
              child: FutureBuilder<List<dynamic>>(
                future: apiService.getMenuItems(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return Center(
                      child: Text(langProvider.getText('No menu items', 'آیتم منو یافت نشد')),
                    );
                  }

                  final menuItems = snapshot.data!;
                  final mainItems = menuItems
                      .where((item) => item['parent_id'] == null)
                      .toList();

                  mainItems.sort((a, b) {
                    final aOrder = a['order_index'] ?? 999;
                    final bOrder = b['order_index'] ?? 999;
                    return aOrder.compareTo(bOrder);
                  });

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: mainItems.length,
                    itemBuilder: (context, index) {
                      final item = mainItems[index];
                      final subItems = menuItems
                          .where((subItem) => subItem['parent_id'] == item['id'])
                          .toList();
                      final hasSubItems = subItems.isNotEmpty;
                      final isExpanded = expandedItems[item['id']] ?? false;

                      return _buildMobileMenuItem(
                        context,
                        item,
                        subItems,
                        hasSubItems,
                        isExpanded,
                        langProvider,
                      );
                    },
                  );
                },
              ),
            ),
            // Footer buttons
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                border: Border(
                  top: BorderSide(
                    color: Colors.grey.withOpacity(0.2),
                  ),
                ),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        context.go('/contact');
                      },
                      icon: const Icon(Icons.phone),
                      label: Text(langProvider.getText('Contact Us', 'تماس با ما')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff009999),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _launchURL('mailto:info@pishrogamkhodro.com'),
                          icon: const Icon(Icons.email, size: 18),
                          label: Text(langProvider.getText('Email', 'ایمیل')),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _launchURL('tel:+1234567890'),
                          icon: const Icon(Icons.call, size: 18),
                          label: Text(langProvider.getText('Call', 'تماس')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileMenuItem(
    BuildContext context,
    Map<String, dynamic> item,
    List<dynamic> subItems,
    bool hasSubItems,
    bool isExpanded,
    LanguageProvider langProvider,
  ) {
    final title = langProvider.languageCode == 'en'
        ? (item['title_en'] ?? item['title_fa'])
        : (item['title_fa'] ?? item['title_en']);

    bool isSpecialItem = item['title_fa'] == 'ثبت شکایت' ||
        item['title_fa'] == 'اطلاعیه های فروش';

    return Column(
      children: [
        InkWell(
          onTap: () {
            if (hasSubItems) {
              setState(() {
                expandedItems[item['id']] = !isExpanded;
              });
            } else {
              Navigator.pop(context);
              final route = item['route'];
              if (route != null && route != '#') {
                if (item['is_external'] == true ||
                    route.toString().startsWith('http')) {
                  _launchURL(route);
                } else {
                  context.go(route);
                }
              }
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: BoxDecoration(
              color: isSpecialItem
                  ? const Color(0xff009999).withOpacity(0.05)
                  : Colors.transparent,
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey.withOpacity(0.1),
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getIconForMenu(item['title_en'], item['title_fa']),
                  size: 22,
                  color: isSpecialItem
                      ? const Color(0xff009999)
                      : const Color(0xFF686869),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: isSpecialItem ? FontWeight.w700 : FontWeight.w500,
                      color: isSpecialItem
                          ? const Color(0xff009999)
                          : const Color(0xFF686869),
                    ),
                  ),
                ),
                if (hasSubItems)
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.grey[600],
                    ),
                  ),
                if (item['is_external'] == true)
                  Icon(
                    Icons.open_in_new,
                    size: 16,
                    color: Colors.grey[400],
                  ),
              ],
            ),
          ),
        ),
        if (hasSubItems && isExpanded)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: Column(
              children: subItems.map((subItem) {
                final subTitle = langProvider.languageCode == 'en'
                    ? (subItem['title_en'] ?? subItem['title_fa'])
                    : (subItem['title_fa'] ?? subItem['title_en']);

                return InkWell(
                  onTap: () {
                    Navigator.pop(context);
                    final route = subItem['route'];
                    if (route != null && route != '#') {
                      if (subItem['is_external'] == true ||
                          route.toString().startsWith('http')) {
                        _launchURL(route);
                      } else {
                        context.go(route);
                      }
                    }
                  },
                  child: Container(
                    padding: EdgeInsets.only(
                      left: langProvider.isRTL ? 20 : 52,
                      right: langProvider.isRTL ? 52 : 20,
                      top: 12,
                      bottom: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.withOpacity(0.1),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: const Color(0xff009999).withOpacity(0.4),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            subTitle,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF686869),
                            ),
                          ),
                        ),
                        if (subItem['is_external'] == true)
                          Icon(
                            Icons.open_in_new,
                            size: 14,
                            color: Colors.grey[400],
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }

  IconData _getIconForMenu(String? titleEn, String? titleFa) {
    if (titleEn == 'TIGARD MOTOR' || titleFa == 'تیگارد موتور') {
      return Icons.business;
    } else if (titleEn == 'PRODUCTS' || titleFa == 'محصولات') {
      return Icons.directions_car;
    } else if (titleEn == 'SALES' || titleFa == 'فروش') {
      return Icons.shopping_cart;
    } else if (titleEn == 'AFTER SALES SERVICE' || titleFa == 'خدمات پس از فروش') {
      return Icons.build;
    } else if (titleEn == 'DEALERSHIPS' || titleFa == 'امور نمایندگی ها') {
      return Icons.store;
    } else if (titleEn == 'CUSTOMER AFFAIRS' || titleFa == 'امور مشتریان') {
      return Icons.people;
    } else if (titleEn == 'NEWS & ARTICLES' || titleFa == 'اخبار و مقالات') {
      return Icons.article;
    }
    return Icons.circle_outlined;
  }

  void _showSearchDialog(BuildContext context, LanguageProvider langProvider) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Row(
            children: [
              const Icon(Icons.search, color: Color(0xff009999)),
              const SizedBox(width: 12),
              Text(langProvider.getText('Search', 'جستجو')),
            ],
          ),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: langProvider.getText(
                'Search for products, services...',
                'جستجو برای محصولات، خدمات...',
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(
                  color: Color(0xff009999),
                  width: 2,
                ),
              ),
            ),
            onSubmitted: (value) {
              Navigator.pop(context);
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                langProvider.getText('Cancel', 'لغو'),
                style: const TextStyle(color: Color(0xFF686869)),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff009999),
              ),
              child: Text(langProvider.getText('Search', 'جستجو')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      print('Error launching URL: $e');
    }
  }
}