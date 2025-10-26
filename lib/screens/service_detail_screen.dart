import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import '../providers/language_provider.dart';
import '../services/api_service.dart';
import '../widgets/custom_navbar.dart';
import '../widgets/footer.dart';

class ServiceDetailScreen extends StatefulWidget {
  final String serviceId;

  const ServiceDetailScreen({
    super.key,
    required this.serviceId,
  });

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final apiService = Provider.of<ApiService>(context, listen: false);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1200;
    final isTablet = screenWidth > 768 && screenWidth <= 1200;
    final isMobile = screenWidth <= 768;

    return Directionality(
      textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.of(context).pop(),
          backgroundColor: const Color(0xff009999),
          child: Icon(
            langProvider.isRTL ? Icons.arrow_forward : Icons.arrow_back,
            color: Colors.white,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
        body: Column(
          children: [
            // Fixed Navbar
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
            // Main Content
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: apiService.getServiceById(widget.serviceId),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError || !snapshot.hasData) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            langProvider.getText(
                              'Service not found',
                              'سرویس یافت نشد',
                            ),
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final service = snapshot.data!;
                  return SingleChildScrollView(
                    controller: _scrollController,
                    child: Column(
                      children: [
                        _buildHeroSection(
                          context,
                          service,
                          langProvider,
                          isDesktop,
                          isTablet,
                          isMobile,
                        ),
                        _buildContentSection(
                          context,
                          service,
                          langProvider,
                          isDesktop,
                          isTablet,
                          isMobile,
                        ),
                        _buildFeaturesSection(
                          context,
                          service,
                          langProvider,
                          isDesktop,
                          isTablet,
                          isMobile,
                        ),
                        _buildContactSection(
                          context,
                          langProvider,
                          isDesktop,
                          isTablet,
                          isMobile,
                        ),
                        const Footer(),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeroSection(
    BuildContext context,
    Map<String, dynamic> service,
    LanguageProvider langProvider,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
  ) {
    final imageUrl = service['image_url'];
    final title = langProvider.getText(
      service['title_en'] ?? '',
      service['title_fa'] ?? '',
    );

    return Container(
      height: isMobile ? 300 : (isTablet ? 400 : 500),
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Background Image
          if (imageUrl != null)
            _buildNetworkImage(imageUrl)
          else
            Container(
              color: const Color(0xff009999).withOpacity(0.1),
              child: Icon(
                Icons.build_circle,
                size: isMobile ? 80 : 120,
                color: const Color(0xff009999).withOpacity(0.3),
              ),
            ),
          // Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),
          // Title
          Positioned(
            bottom: isMobile ? 30 : (isTablet ? 50 : 60),
            left: langProvider.isRTL ? null : (isMobile ? 20 : 60),
            right: langProvider.isRTL ? (isMobile ? 20 : 60) : null,
            child: Container(
              constraints: BoxConstraints(
                maxWidth: isMobile ? 300 : (isTablet ? 500 : 700),
              ),
              child: Text(
                title,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: isMobile ? 28 : (isTablet ? 36 : 48),
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContentSection(
    BuildContext context,
    Map<String, dynamic> service,
    LanguageProvider langProvider,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
  ) {
    final description = langProvider.getText(
      service['description_en'] ?? '',
      service['description_fa'] ?? '',
    );

    return Container(
      constraints: BoxConstraints(
        maxWidth: isDesktop ? 1200 : double.infinity,
      ),
      padding: EdgeInsets.all(isMobile ? 20 : (isTablet ? 40 : 60)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            langProvider.getText('About This Service', 'درباره این سرویس'),
            style: TextStyle(
              fontSize: isMobile ? 24 : (isTablet ? 28 : 32),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            description,
            style: TextStyle(
              fontSize: isMobile ? 14 : (isTablet ? 15 : 16),
              height: 1.8,
              color: Colors.grey[700],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(
    BuildContext context,
    Map<String, dynamic> service,
    LanguageProvider langProvider,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
  ) {
    // Example features - you can customize these based on your API
    final features = [
      {
        'icon': Icons.verified_user,
        'title_en': 'Professional Service',
        'title_fa': 'سرویس حرفه‌ای',
        'desc_en': 'Certified technicians',
        'desc_fa': 'تکنسین‌های گواهی شده',
      },
      {
        'icon': Icons.access_time,
        'title_en': 'Quick Turnaround',
        'title_fa': 'انجام سریع',
        'desc_en': 'Fast and efficient',
        'desc_fa': 'سریع و کارآمد',
      },
      {
        'icon': Icons.price_check,
        'title_en': 'Fair Pricing',
        'title_fa': 'قیمت منصفانه',
        'desc_en': 'Transparent costs',
        'desc_fa': 'هزینه‌های شفاف',
      },
      {
        'icon': Icons.support_agent,
        'title_en': 'Customer Support',
        'title_fa': 'پشتیبانی مشتری',
        'desc_en': '24/7 assistance',
        'desc_fa': 'کمک ۲۴/۷',
      },
    ];

    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : (isTablet ? 40 : 60)),
      color: Colors.grey[50],
      child: Column(
        children: [
          Text(
            langProvider.getText('Service Features', 'ویژگی‌های سرویس'),
            style: TextStyle(
              fontSize: isMobile ? 24 : (isTablet ? 28 : 32),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: isMobile ? 20 : 40),
          isMobile
              ? Column(
                  children: features.map((feature) {
                    return _buildFeatureCard(feature, langProvider, isMobile);
                  }).toList(),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 4 : 2,
                    childAspectRatio: isDesktop ? 1.2 : 1.5,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemCount: features.length,
                  itemBuilder: (context, index) {
                    return _buildFeatureCard(features[index], langProvider, false);
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildFeatureCard(
    Map<String, dynamic> feature,
    LanguageProvider langProvider,
    bool isMobile,
  ) {
    return Container(
      margin: isMobile ? const EdgeInsets.only(bottom: 16) : EdgeInsets.zero,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
            feature['icon'] as IconData,
            size: isMobile ? 40 : 50,
            color: const Color(0xff009999),
          ),
          const SizedBox(height: 12),
          Text(
            langProvider.getText(
              feature['title_en'] as String,
              feature['title_fa'] as String,
            ),
            style: TextStyle(
              fontSize: isMobile ? 16 : 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            langProvider.getText(
              feature['desc_en'] as String,
              feature['desc_fa'] as String,
            ),
            style: TextStyle(
              fontSize: isMobile ? 13 : 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(
    BuildContext context,
    LanguageProvider langProvider,
    bool isDesktop,
    bool isTablet,
    bool isMobile,
  ) {
    return Container(
      padding: EdgeInsets.all(isMobile ? 20 : (isTablet ? 40 : 60)),
      color: const Color(0xff009999).withOpacity(0.05),
      child: Column(
        children: [
          Text(
            langProvider.getText('Ready to Get Started?', 'آماده شروع هستید؟'),
            style: TextStyle(
              fontSize: isMobile ? 24 : (isTablet ? 28 : 32),
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            langProvider.getText(
              'Contact us today to schedule your service',
              'همین امروز با ما تماس بگیرید تا سرویس خود را رزرو کنید',
            ),
            style: TextStyle(
              fontSize: isMobile ? 14 : 16,
              color: Colors.grey[700],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => context.go('/contact'),
            icon: const Icon(Icons.phone_in_talk),
            label: Text(
              langProvider.getText('Contact Us', 'تماس با ما'),
              style: const TextStyle(fontSize: 16),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xff009999),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 32 : 48,
                vertical: isMobile ? 16 : 20,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNetworkImage(String imageUrl) {
    return kIsWeb
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: Colors.grey[200],
                child: const Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: const Color(0xff009999).withOpacity(0.1),
                child: const Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 60,
                    color: Colors.grey,
                  ),
                ),
              );
            },
          )
        : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              color: const Color(0xff009999).withOpacity(0.1),
              child: const Center(
                child: Icon(
                  Icons.broken_image,
                  size: 60,
                  color: Colors.grey,
                ),
              ),
            ),
          );
  }
}