import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/language_provider.dart';

class NavigationBar extends StatelessWidget {
  const NavigationBar({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => context.go('/'),
            child: Text(
              langProvider.getText('PISHRO GAM KHODRO', 'پیشرو گام خودرو'),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          Row(
            children: [
              TextButton(
                onPressed: () => context.go('/'),
                child: Text(langProvider.getText('Home', 'خانه')),
              ),
              TextButton(
                onPressed: () => context.go('/inventory'),
                child: Text(langProvider.getText('Inventory', 'موجودی')),
              ),
              TextButton(
                onPressed: () => context.go('/services'),
                child: Text(langProvider.getText('Services', 'خدمات')),
              ),
              TextButton(
                onPressed: () => context.go('/contact'),
                child: Text(langProvider.getText('Contact', 'تماس')),
              ),
              IconButton(
                onPressed: () => langProvider.toggleLanguage(),
                icon: Text(
                  langProvider.languageCode == 'en' ? 'FA' : 'EN',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}