import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../providers/language_provider.dart';
import '../services/api_service.dart';
import '../widgets/custom_navbar.dart';
import '../widgets/footer.dart';
import '../widgets/service_card.dart';
import 'package:flutter/foundation.dart'; // For kIsWeb
import '../screens/featured_vehicle_card.dart';
import 'dart:html' as html;
import '../utils/seo_helper.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    SEOHelper.updateMetaTags(
      title: 'Pishro Gam Khodro - Premium Automotive Sales & Service',
      description: 'Leading automotive dealership offering quality vehicles, professional maintenance, and certified after-sales service. Browse our inventory and book service online.',
      keywords: 'car dealership, automotive service, vehicle sales, car maintenance, Pishro Gam Khodro',
      url: 'https://pishrogamkhodro.com/',
    );
    _scrollController.addListener(() {
      setState(() {
        _showBackToTop = _scrollController.offset > 300;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final apiService = Provider.of<ApiService>(context, listen: false);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1200;

    return Directionality(
      textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Stack(
          children: [
            // Main content with padding for fixed navbar
            Positioned.fill(
              child: Column(
                children: [
                  // Fixed Navbar Container
                  Container(
                    height: isDesktop ? 105 : 70,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const CustomNavbar(),
                  ),
                  // Scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        children: [
                          _buildHeroSlider(apiService, langProvider),
                          _buildQuickActions(context, langProvider),
                          _buildFeaturedVehicles(apiService, langProvider),
                          _buildServicesSection(apiService, langProvider),
                          _buildWhyChooseUs(langProvider),
                          const Footer(),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Back to top button
            if (_showBackToTop)
              Positioned(
                bottom: 20,
                right: langProvider.isRTL ? null : 20,
                left: langProvider.isRTL ? 20 : null,
                child: FloatingActionButton(
                  backgroundColor: Theme.of(context).primaryColor,
                  onPressed: () {
                    _scrollController.animateTo(
                      0,
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: const Icon(Icons.arrow_upward),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ... rest of your methods remain the same
 Widget _buildHeroSlider(ApiService apiService, LanguageProvider langProvider) {
  return FutureBuilder<List<dynamic>>(
    future: apiService.getSliders(),
    builder: (context, snapshot) {
      final screenWidth = MediaQuery.of(context).size.width;
      final isDesktop = screenWidth > 1200;
      final isTablet = screenWidth > 768 && screenWidth <= 1200;
      final isMobile = screenWidth <= 768;

      // Responsive heights
      double sliderHeight;
      double titleFontSize;
      double subtitleFontSize;
      double bottomPosition;
      double horizontalPadding;

      if (isDesktop) {
        sliderHeight = MediaQuery.of(context).size.height * 0.9;
        titleFontSize = 48;
        subtitleFontSize = 20;
        bottomPosition = 80;
        horizontalPadding = 50;
      } else if (isTablet) {
        sliderHeight = MediaQuery.of(context).size.height * 0.7;
        titleFontSize = 36;
        subtitleFontSize = 18;
        bottomPosition = 60;
        horizontalPadding = 40;
      } else {
        sliderHeight = MediaQuery.of(context).size.height * 0.6;
        titleFontSize = 24;
        subtitleFontSize = 14;
        bottomPosition = 40;
        horizontalPadding = 20;
      }

      if (!snapshot.hasData) {
        return Container(
          height: sliderHeight,
          color: Colors.grey[200],
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      final sliders = snapshot.data!;

      return CarouselSlider(
        options: CarouselOptions(
          height: sliderHeight,
          viewportFraction: 1.0,
          autoPlay: true,
          autoPlayInterval: const Duration(seconds: 5),
          enlargeCenterPage: false,
        ),
        items: sliders.map((slider) {
          return Stack(
            fit: StackFit.expand,
            children: [
              // Image with responsive handling
              kIsWeb
                  ? Image.network(
                      slider['image_url'],
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[200],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Theme.of(context).primaryColor.withOpacity(0.1),
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.broken_image, size: 50, color: Colors.grey),
                              SizedBox(height: 8),
                              Text('Image failed to load',
                                  style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        );
                      },
                    )
                  : CachedNetworkImage(
                      imageUrl: slider['image_url'],
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey[200],
                        child: const Center(child: CircularProgressIndicator()),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image, size: 50, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Image failed to load',
                                style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      ),
                    ),
              // Gradient overlay
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
              // Text content - responsive positioning
              Positioned(
                bottom: bottomPosition,
                left: langProvider.isRTL ? null : horizontalPadding,
                right: langProvider.isRTL ? horizontalPadding : null,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: isMobile
                        ? screenWidth - (horizontalPadding * 2)
                        : screenWidth * 0.6,
                  ),
                  child: Column(
                    crossAxisAlignment: langProvider.isRTL
                        ? CrossAxisAlignment.end
                        : CrossAxisAlignment.start,
                    children: [
                      Text(
                        langProvider.getText(
                          slider['title_en'] ?? '',
                          slider['title_fa'] ?? '',
                        ),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.bold,
                          height: 1.2,
                        ),
                        maxLines: isMobile ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: isMobile ? 8 : 16),
                      Text(
                        langProvider.getText(
                          slider['subtitle_en'] ?? '',
                          slider['subtitle_fa'] ?? '',
                        ),
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: subtitleFontSize,
                          height: 1.4,
                        ),
                        maxLines: isMobile ? 2 : 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }).toList(),
      );
    },
  );
}


// Don't forget to import these at the top of your file:
// import 'package:flutter/foundation.dart'; // For kIsWeb

  Widget _buildQuickActions(BuildContext context, LanguageProvider langProvider) {
  final actions = [
    {
      'icon': Icons.sell_sharp,
      'title_en': 'Veterans',
      'title_fa': 'فروش جانبازان',
      'route': '#',
      'color': Theme.of(context).primaryColor,
    },
    {
      'icon': Icons.build_circle,
      'title_en': 'Book Service',
      'title_fa': 'رزرو سرویس',
      'route': '/services',
      'color': const Color(0xFF686869),
    },
    {
      'icon': Icons.calculate,
      'title_en': 'Get Quote',
      'title_fa': 'دریافت قیمت',
      'route': '/contact',
      'color': Theme.of(context).primaryColor,
    },
    {
      'icon': Icons.phone_in_talk,
      'title_en': 'Contact Us',
      'title_fa': 'تماس با ما',
      'route': '/contact',
      'color': const Color(0xFF686869),
    },
  ];

  final screenWidth = MediaQuery.of(context).size.width;
  final isDesktop = screenWidth > 1200;
  final isTablet = screenWidth > 768 && screenWidth <= 1200;
  final isMobile = screenWidth <= 768;

  // Determine grid layout based on screen size
  int crossAxisCount;
  double childAspectRatio;
  EdgeInsets padding;
  double iconSize;
  double fontSize;

  if (isDesktop) {
    crossAxisCount = 4; // All 4 items in one row
    childAspectRatio = 1.2;
    padding = const EdgeInsets.symmetric(vertical: 40, horizontal: 60);
    iconSize = 80;
    fontSize = 16;
  } else if (isTablet) {
    crossAxisCount = 2; // 2 items per row
    childAspectRatio = 1.5;
    padding = const EdgeInsets.symmetric(vertical: 30, horizontal: 30);
    iconSize = 70;
    fontSize = 14;
  } else {
    crossAxisCount = 2; // 2 items per row on mobile, or use 1 for single column
    childAspectRatio = 1.3;
    padding = const EdgeInsets.symmetric(vertical: 20, horizontal: 16);
    iconSize = 50;
    fontSize = 13;
  }

  return Container(
    padding: padding,
    child: GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        childAspectRatio: childAspectRatio,
        crossAxisSpacing: isMobile ? 12 : 20,
        mainAxisSpacing: isMobile ? 12 : 20,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return InkWell(
          onTap: () => context.go(action['route'] as String),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.all(isMobile ? 16 : 20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  spreadRadius: 2,
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  action['icon'] as IconData,
                  size: iconSize,
                  color: action['color'] as Color,
                ),
                SizedBox(height: isMobile ? 8 : 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    langProvider.getText(
                      action['title_en'] as String,
                      action['title_fa'] as String,
                    ),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

  Widget _buildFeaturedVehicles(ApiService apiService, LanguageProvider langProvider) {
  return Container(
    padding: const EdgeInsets.all(0),
    color: Colors.grey[50],
    child: Column(
      children: [
        FutureBuilder<Map<String, dynamic>>(
          future: apiService.getVehicles(isFeatured: true, limit: 6),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            print('=== DEBUG: Featured vehicles response ===');
            print('Full response: ${snapshot.data}');
            
            final vehicles = snapshot.data!['data'] as List;
            print('Vehicles count: ${vehicles.length}');
            
            for (int i = 0; i < vehicles.length; i++) {
              print('Vehicle $i: ${vehicles[i]}');
              print('Vehicle $i images: ${vehicles[i]['images']}');
            }

            return Column(
              children: vehicles.asMap().entries.map((entry) {
                final index = entry.key;
                final vehicle = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FeaturedVehicleCard(
                    vehicle: vehicle,
                    isRTL: langProvider.isRTL,
                    index: index,
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    ),
  );
}

  Widget _buildServicesSection(ApiService apiService, LanguageProvider langProvider) {
  return FutureBuilder<List<dynamic>>(
    future: apiService.getServices(),
    builder: (context, snapshot) {
      final screenWidth = MediaQuery.of(context).size.width;
      final isDesktop = screenWidth > 1200;
      final isTablet = screenWidth > 768 && screenWidth <= 1200;
      final isMobile = screenWidth <= 768;

      // Responsive parameters
      int crossAxisCount;
      double childAspectRatio;
      EdgeInsets padding;
      double crossAxisSpacing;
      double mainAxisSpacing;
      int itemCount;

      if (isDesktop) {
        crossAxisCount = 4;
        childAspectRatio = 1.0;
        padding = const EdgeInsets.all(40);
        crossAxisSpacing = 20;
        mainAxisSpacing = 20;
        itemCount = 4;
      } else if (isTablet) {
        crossAxisCount = 2;
        childAspectRatio = 1.1;
        padding = const EdgeInsets.symmetric(horizontal: 30, vertical: 30);
        crossAxisSpacing = 16;
        mainAxisSpacing = 16;
        itemCount = 4;
      } else {
        crossAxisCount = 1;
        childAspectRatio = 1.8;
        padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 20);
        crossAxisSpacing = 12;
        mainAxisSpacing = 12;
        itemCount = 4;
      }

      if (!snapshot.hasData) {
        return Container(
          padding: padding,
          child: const Center(child: CircularProgressIndicator()),
        );
      }

      final services = snapshot.data!;

      return Container(
        padding: padding,
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: childAspectRatio,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
          ),
          itemCount: services.length.clamp(0, itemCount),
          itemBuilder: (context, index) {
            return ServiceCard(service: services[index]);
          },
        ),
      );
    },
  );
}

  Widget _buildWhyChooseUs(LanguageProvider langProvider) {
  final screenWidth = MediaQuery.of(context).size.width;
  final isDesktop = screenWidth > 1200;
  final isTablet = screenWidth > 768 && screenWidth <= 1200;
  final isMobile = screenWidth <= 768;

  final features = [
    {
      'icon': Icons.verified,
      'title_en': 'Certified Quality',
      'title_fa': 'کیفیت تضمین شده',
      'desc_en': 'All vehicles undergo thorough inspection',
      'desc_fa': 'تمام خودروها بازرسی کامل می‌شوند',
    },
    {
      'icon': Icons.attach_money,
      'title_en': 'Best Prices',
      'title_fa': 'بهترین قیمت‌ها',
      'desc_en': 'Competitive pricing guaranteed',
      'desc_fa': 'قیمت‌های رقابتی تضمین شده',
    },
    {
      'icon': Icons.support_agent,
      'title_en': '24/7 Support',
      'title_fa': 'پشتیبانی ۲۴/۷',
      'desc_en': 'Round the clock customer service',
      'desc_fa': 'خدمات مشتری شبانه‌روزی',
    },
    {
      'icon': Icons.handshake,
      'title_en': 'Trusted Partner',
      'title_fa': 'شریک قابل اعتماد',
      'desc_en': 'Years of industry experience',
      'desc_fa': 'سال‌ها تجربه در صنعت',
    },
  ];

  // Responsive sizing
  double titleFontSize = isDesktop ? 36 : (isTablet ? 28 : 24);
  double iconSize = isDesktop ? 64 : (isTablet ? 52 : 48);
  double featureTitleSize = isDesktop ? 20 : (isTablet ? 18 : 16);
  double descriptionSize = isDesktop ? 14 : (isTablet ? 13 : 12);
  EdgeInsets padding = EdgeInsets.all(isDesktop ? 40 : (isTablet ? 30 : 20));

  return Container(
    padding: padding,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Theme.of(context).primaryColor.withOpacity(0.1),
          Colors.white,
        ],
      ),
    ),
    child: Column(
      children: [
        Text(
          langProvider.getText('Why Choose Us', 'چرا ما را انتخاب کنید'),
          style: TextStyle(
            fontSize: titleFontSize,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: isDesktop ? 40 : (isTablet ? 30 : 20)),
        
        // Mobile: Column layout, Tablet/Desktop: Row layout
        isMobile
            ? Column(
                children: features.map((feature) {
                  return Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          spreadRadius: 2,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Icon(
                          feature['icon'] as IconData,
                          size: iconSize,
                          color: Theme.of(context).primaryColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          langProvider.getText(
                            feature['title_en'] as String,
                            feature['title_fa'] as String,
                          ),
                          style: TextStyle(
                            fontSize: featureTitleSize,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          langProvider.getText(
                            feature['desc_en'] as String,
                            feature['desc_fa'] as String,
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: descriptionSize,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: features.map((feature) {
                  return Expanded(
                    child: Container(
                      margin: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 10 : 6,
                      ),
                      padding: EdgeInsets.all(isDesktop ? 20 : 16),
                      child: Column(
                        children: [
                          Icon(
                            feature['icon'] as IconData,
                            size: iconSize,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            langProvider.getText(
                              feature['title_en'] as String,
                              feature['title_fa'] as String,
                            ),
                            style: TextStyle(
                              fontSize: featureTitleSize,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            langProvider.getText(
                              feature['desc_en'] as String,
                              feature['desc_fa'] as String,
                            ),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: descriptionSize,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
      ],
    ),
  );
}

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

// ... VehicleCard and ServiceCard widgets remain the same
class VehicleCard extends StatelessWidget {
  final Map<String, dynamic> vehicle;

  const VehicleCard({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.grey[200],
              child: const Icon(Icons.directions_car, size: 50),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              '${vehicle['brand_en']} ${vehicle['model_en']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}


