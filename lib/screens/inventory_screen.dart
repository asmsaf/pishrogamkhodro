import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../widgets/custom_navbar.dart';
import '../widgets/footer.dart';
import '../utils/seo_helper.dart'; 

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});
  
  
  @override
  Widget build(BuildContext context) {
    // Call SEO helper here
    SEOHelper.updateMetaTags(
      title: 'Vehicle Inventory - Pishro Gam Khodro',
      description: 'Browse our extensive inventory of quality certified vehicles. Find your perfect car today.',
      keywords: 'car inventory, vehicles for sale, buy car, certified vehicles',
      url: 'https://yourdomain.com/inventory',
    );
    final langProvider = Provider.of<LanguageProvider>(context);

    return Directionality(
      textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 100,
              floating: true,
              pinned: true,
              backgroundColor: Colors.white,
              flexibleSpace: const CustomNavbar(),
            ),
            SliverToBoxAdapter(
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                ),
                child: Center(
                  child: Text(
                    langProvider.getText('Our Inventory', 'موجودی ما'),
                    style: const TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Container(
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    langProvider.getText('Vehicles will be displayed here', 'خودروها در اینجا نمایش داده خواهند شد'),
                    style: const TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: Footer(),
            ),
          ],
        ),
      ),
    );
  }
}