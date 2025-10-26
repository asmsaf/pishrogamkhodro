import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../providers/language_provider.dart';

class ServiceCard extends StatelessWidget {
  final Map<String, dynamic> service;
  
  const ServiceCard({super.key, required this.service});
  
  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    
    // Get icon from service data or use default
    IconData serviceIcon = Icons.build;
    if (service['icon'] != null) {
      switch (service['icon']) {
        case 'security':
          serviceIcon = Icons.security;
          break;
        case 'computer':
          serviceIcon = Icons.computer;
          break;
        case 'tire_repair':
          serviceIcon = Icons.tire_repair;
          break;
        case 'oil_barrel':
          serviceIcon = Icons.oil_barrel;
          break;
        case 'car_repair':
          serviceIcon = Icons.car_repair;
          break;
        case 'settings':
          serviceIcon = Icons.settings;
          break;
        case 'build_circle':
          serviceIcon = Icons.build_circle;
          break;
        default:
          serviceIcon = Icons.build;
      }
    }
    
    return InkWell(
      onTap: () {
        // Navigate to service detail page
        if (service['id'] != null) {
          context.go('/service/${service['id']}');
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 4,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(
            minHeight: 200,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Service Icon
              Icon(
                serviceIcon,
                size: 70,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 16),
              
              // Service Title
              Text(
                langProvider.getText(
                  service['title_en'] as String? ?? 'Service',
                  service['title_fa'] as String? ?? 'خدمت',
                ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              
              // Service Description
              if (service['description_en'] != null || service['description_fa'] != null)
                Flexible(
                  child: Text(
                    langProvider.getText(
                      service['description_en'] as String? ?? '',
                      service['description_fa'] as String? ?? '',
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              
              // Price if available
              if (service['price'] != null) ...[
                const SizedBox(height: 12),
                Text(
                  '${service['price']}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
              
              // Duration if available
              if (service['duration'] != null) ...[
                const SizedBox(height: 4),
                Text(
                  '${service['duration']} ${langProvider.getText("min", "دقیقه")}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[500],
                  ),
                ),
              ],
              
              // "Learn More" indicator
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    langProvider.getText('Learn More', 'اطلاعات بیشتر'),
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    langProvider.isRTL ? Icons.arrow_back : Icons.arrow_forward,
                    size: 16,
                    color: Theme.of(context).primaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}