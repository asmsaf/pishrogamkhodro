import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../widgets/custom_navbar.dart';
import '../widgets/footer.dart';

class VehicleDetailScreen extends StatelessWidget {
  final String vehicleId;
  
  const VehicleDetailScreen({super.key, required this.vehicleId});

  @override
  Widget build(BuildContext context) {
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
                padding: const EdgeInsets.all(40),
                child: Center(
                  child: Text(
                    langProvider.getText(
                      'Vehicle Details - ID: $vehicleId',
                      'جزئیات خودرو - شناسه: $vehicleId'
                    ),
                    style: const TextStyle(fontSize: 24),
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