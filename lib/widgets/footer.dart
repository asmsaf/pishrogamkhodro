import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/language_provider.dart';
import '../services/api_service.dart';
import 'package:flutter/foundation.dart';

// Conditional imports
import 'enamad_web.dart' if (dart.library.io) 'enamad_mobile.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final apiService = Provider.of<ApiService>(context, listen: false);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth <= 768;
    
    return FutureBuilder<Map<String, dynamic>>(
      future: apiService.getSiteSettings(),
      builder: (context, snapshot) {
        final settings = snapshot.data ?? {};
        
        return Container(
          padding: EdgeInsets.all(isMobile ? 20 : 40),
          decoration: const BoxDecoration(
            color: Color(0xFF000000),
          ),
          child: Column(
            children: [
              isMobile 
                ? Wrap(
                    spacing: 20,
                    runSpacing: 30,
                    children: _buildFooterSections(langProvider, settings, isMobile),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _buildFooterSections(langProvider, settings, isMobile),
                  ),
              const SizedBox(height: 40),
              Container(
                padding: const EdgeInsets.only(top: 20),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.white24),
                  ),
                ),
                child: Text(
                  '© 2024 Pishro Gam Khodro. All rights reserved',
                  style: TextStyle(color: Colors.white.withOpacity(0.5)),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildFooterSections(LanguageProvider langProvider, Map<String, dynamic> settings, bool isMobile) {
    return [
      // Company Info
      _buildSection(
        width: isMobile ? double.infinity : null,
        child: Column(
          crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Text(
              langProvider.getText('About Us', 'درباره ما'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              langProvider.getText(
                'Your trusted automotive partner\nsince 2010',
                'شریک قابل اعتماد خودرویی شما\nاز سال ۱۳۸۹',
              ),
              style: const TextStyle(color: Colors.white70),
              textAlign: isMobile ? TextAlign.center : TextAlign.start,
            ),
          ],
        ),
      ),
      
      // Contact Info
      _buildSection(
        width: isMobile ? double.infinity : null,
        child: Column(
          crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Text(
              langProvider.getText('Contact', 'تماس'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              settings['phone'] ?? '+98 21 22113113, +98 21 22380251',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              settings['email'] ?? 'info@pishrogamkhodro.com',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            Text(
              langProvider.getText(
                settings['address_en'] ?? '123 Main St, Tehran',
                settings['address_fa'] ?? 'تهران، خیابان اصلی',
              ),
              style: const TextStyle(color: Colors.white70),
              textAlign: isMobile ? TextAlign.center : TextAlign.start,
            ),
          ],
        ),
      ),
      
      // Working Hours and Enamad
      _buildSection(
        width: isMobile ? double.infinity : null,
        child: Column(
          crossAxisAlignment: isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
          children: [
            Text(
              langProvider.getText('Working Hours', 'ساعات کاری'),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              langProvider.getText(
                settings['working_hours_en'] ?? 'Mon-Sat: 8AM-6PM',
                settings['working_hours_fa'] ?? 'شنبه-پنجشنبه: ۸-۱۸',
              ),
              style: const TextStyle(color: Colors.white70),
              textAlign: isMobile ? TextAlign.center : TextAlign.start,
            ),
            const SizedBox(height: 20),
            // Enamad Trust Seal
            const EnamadBadge(),
          ],
        ),
      ),
    ];
  }

  Widget _buildSection({required Widget child, double? width}) {
    if (width != null) {
      return SizedBox(width: width, child: child);
    }
    return Expanded(child: child);
  }
}