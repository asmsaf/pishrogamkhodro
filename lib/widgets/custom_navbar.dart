import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/language_provider.dart';
import '../services/api_service.dart';
import 'mobile_drawer.dart';
import 'dart:async';

class CustomNavbar extends StatefulWidget {
  const CustomNavbar({super.key});

  @override
  State<CustomNavbar> createState() => _CustomNavbarState();
}

class _CustomNavbarState extends State<CustomNavbar> with TickerProviderStateMixin {
  int? hoveredMenuIndex;
  Timer? _hoverTimer;
  bool _isDropdownVisible = false;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  final GlobalKey _menuRowKey = GlobalKey();
  OverlayEntry? _overlayEntry;
  final List<GlobalKey> _menuItemKeys = [];

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
  }

  @override
  void dispose() {
    _hoverTimer?.cancel();
    _slideController.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showDropdown(int menuId, int menuIndex, List<dynamic> menuItems) {
    //print('Show dropdown for menuId: $menuId, index: $menuIndex');
    _hoverTimer?.cancel();
    
    if (hoveredMenuIndex != menuId) {
      setState(() {
        hoveredMenuIndex = menuId;
        _isDropdownVisible = true;
      });

      _removeOverlay();

      // Get the render box of the specific menu item
      final menuItemKey = _menuItemKeys[menuIndex];
      final RenderBox? menuItemBox = menuItemKey.currentContext?.findRenderObject() as RenderBox?;
      
      if (menuItemBox != null) {
        final menuItemPosition = menuItemBox.localToGlobal(Offset.zero);
        final menuItemSize = menuItemBox.size;
        
        _overlayEntry = OverlayEntry(
          builder: (context) => _buildOverlayDropdown(
            context,
            menuItems.firstWhere((item) => item['id'] == menuId),
            menuItems.where((subItem) => subItem['parent_id'] == menuId).toList(),
            menuItemPosition,
            menuItemSize,
          ),
        );

        Overlay.of(context).insert(_overlayEntry!);
        _slideController.reset();
        _slideController.forward();
      }
    }
  }

  void _showMoreDropdown(List<dynamic> hiddenItems) {
    //print('Show More dropdown');
    _hoverTimer?.cancel();
    
    if (hoveredMenuIndex != -1) {
      setState(() {
        hoveredMenuIndex = -1;
        _isDropdownVisible = true;
      });

      _removeOverlay();

      // Get position from the menu row
      final RenderBox? menuRowBox = _menuRowKey.currentContext?.findRenderObject() as RenderBox?;
      
      if (menuRowBox != null) {
        final menuRowPosition = menuRowBox.localToGlobal(Offset.zero);
        final menuRowSize = menuRowBox.size;
        
        _overlayEntry = OverlayEntry(
          builder: (context) => _buildOverlayMoreDropdown(
            context,
            hiddenItems,
            menuRowPosition,
            menuRowSize,
          ),
        );

        Overlay.of(context).insert(_overlayEntry!);
        _slideController.reset();
        _slideController.forward();
      }
    }
  }

  void _hideDropdown() {
    //print('Hide dropdown');
    _hoverTimer?.cancel();
    _hoverTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          hoveredMenuIndex = null;
          _isDropdownVisible = false;
        });
        _slideController.reverse().then((_) {
          _removeOverlay();
        });
      }
    });
  }

  void _cancelHideDropdown() {
    //('Cancel hide dropdown');
    _hoverTimer?.cancel();
  }

  Widget _buildOverlayDropdown(
    BuildContext context,
    Map<String, dynamic> parentItem,
    List<dynamic> subItems,
    Offset menuPosition,
    Size menuSize,
  ) {
    final langProvider = Provider.of<LanguageProvider>(context);
    
    return Positioned(
      top: menuPosition.dy + menuSize.height + 5,
      left: _calculateDropdownLeft(menuPosition, menuSize, 350.0, langProvider.isRTL),
      child: Material(
        elevation: 0,
        color: Colors.transparent,
        child: MouseRegion(
          onEnter: (_) => _cancelHideDropdown(),
          onExit: (_) => _hideDropdown(),
          child: AnimatedBuilder(
            animation: _slideController,
            builder: (context, child) {
              return Transform.translate(
                offset: _slideAnimation.value * 50,
                child: Opacity(
                  opacity: _slideController.value,
                  child: _buildDropdownMenu(context, parentItem, subItems, langProvider),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildOverlayMoreDropdown(
    BuildContext context,
    List<dynamic> hiddenItems,
    Offset menuPosition,
    Size menuSize,
  ) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    
    // Calculate position for More dropdown
    double left;
    if (langProvider.isRTL) {
      // For RTL, position the dropdown near the left edge of the menu row
      left = menuPosition.dx + 150;
    } else {
      // For LTR, position the dropdown near the right edge of the menu row
      left = menuPosition.dx + menuSize.width - 350; // 250 is dropdown width
    }
    
    // Ensure dropdown stays within screen bounds
    left = left.clamp(10.0, screenWidth - 250 - 10.0);
    
    return Positioned(
      top: menuPosition.dy + menuSize.height + 5,
      left: left,
      child: Material(
        elevation: 0,
        color: Colors.transparent,
        child: MouseRegion(
          onEnter: (_) => _cancelHideDropdown(),
          onExit: (_) => _hideDropdown(),
          child: AnimatedBuilder(
            animation: _slideController,
            builder: (context, child) {
              return Transform.translate(
                offset: _slideAnimation.value * 20,
                child: Opacity(
                  opacity: _slideController.value,
                  child: _buildMoreDropdownMenu(hiddenItems, langProvider),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  double _calculateDropdownLeft(Offset menuPosition, Size menuSize, double dropdownWidth, bool isRTL) {
    final screenWidth = MediaQuery.of(context).size.width;
    double left;
    
    if (isRTL) {
      // For RTL, center the dropdown under the menu item
      left = menuPosition.dx + (menuSize.width / 2) - (dropdownWidth / 2);
    } else {
      // For LTR, center the dropdown under the menu item
      left = menuPosition.dx + (menuSize.width / 2) - (dropdownWidth / 2);
    }
    
    // Ensure dropdown stays within screen bounds
    left = left.clamp(10.0, screenWidth - dropdownWidth - 10.0);
    
    return left;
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
      child: Container(
        constraints: BoxConstraints(
          maxHeight: isDesktop ? 105 : (isTablet ? 80 : 60),
        ),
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top bar only for desktop
            if (isDesktop)
              Container(
                height: 35,
                color: const Color(0xFF000000),
                padding: const EdgeInsets.symmetric(horizontal: 60),
                child: _buildTopBarContent(context, langProvider),
              ),
            // Main navigation bar
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 60 : (isTablet ? 30 : 16),
                ),
                child: Row(
                  textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
                  children: [
                    // Mobile menu button (left for LTR, right for RTL)
                    if (isMobile) ...[
                      IconButton(
                        icon: const Icon(Icons.menu),
                        color: const Color(0xFF686869),
                        iconSize: 28,
                        onPressed: () => _openMobileDrawer(context),
                      ),
                      const SizedBox(width: 8),
                    ],
                    // Logo
                    _buildLogo(context, langProvider, isMobile),
                    // Desktop menu
                    if (isDesktop) ...[
                      const SizedBox(width: 40),
                      Expanded(
                        child: _buildDesktopMenu(context, langProvider, apiService),
                      ),
                    ] else if (isTablet) ...[
                      const Spacer(),
                      // Tablet: Show limited menu items
                      _buildTabletMenu(context, langProvider),
                    ] else
                      const Spacer(),
                    // Action buttons
                    _buildActionButtons(context, langProvider, isDesktop, isMobile),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBarContent(BuildContext context, LanguageProvider langProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Row(
            children: [
              _buildTopBarItem(
                Icons.phone,
                langProvider.getText(
                  'Call: +98 21 22113113',
                  'تماس: 02122113113',
                ),
              ),
              const SizedBox(width: 20),
              Flexible(
                child: _buildTopBarItem(Icons.email, 'info@pishrogamkhodro.com'),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () => langProvider.toggleLanguage(),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xff009999)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, size: 14, color: Color(0xff009999)),
                const SizedBox(width: 4),
                Text(
                  langProvider.languageCode == 'en' ? 'Farsi' : 'انگلیسی',
                  style: const TextStyle(
                    color: Color(0xff009999),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTopBarItem(IconData icon, String text) {
    
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.white70),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildLogo(BuildContext context, LanguageProvider langProvider, bool isMobile) {
  return InkWell(
    onTap: () {
      // Pop all Navigator routes first
      while (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      // Then navigate to home
      context.go('/');
    },
    borderRadius: BorderRadius.circular(8),
    child: Row(
      children: [
        Container(
          width: isMobile ? 35 : 45,
          height: isMobile ? 35 : 45,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xff009999), Color(0xFF2BA9C6)],
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.directions_car,
            color: Colors.white,
            size: isMobile ? 20 : 26,
          ),
        ),
        if (!isMobile) ...[
          const SizedBox(width: 12),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                langProvider.getText('PISHRO GAM', 'پیشرو گام'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF686869),
                  height: 1.1,
                ),
              ),
              Text(
                langProvider.getText('KHODRO', 'خودرو'),
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xff009999),
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ],
      ],
    ),
  );
}

  Widget _buildTabletMenu(BuildContext context, LanguageProvider langProvider) {
    return Row(
      children: [
        /*TextButton(
          onPressed: () => context.go('/inventory'),
          child: Text(
            langProvider.getText('Products', 'محصولات'),
            style: const TextStyle(color: Color(0xFF686869)),
          ),
        ),
        TextButton(
          onPressed: () => context.go('/services'),
          child: Text(
            langProvider.getText('Services', 'خدمات'),
            style: const TextStyle(color: Color(0xFF686869)),
          ),
        ),*/
        IconButton(
          icon: const Icon(Icons.menu),
          color: const Color(0xFF686869),
          onPressed: () => _openMobileDrawer(context),
        ),
      ],
    );
  }

  Widget _buildDesktopMenu(
  BuildContext context,
  LanguageProvider langProvider,
  ApiService apiService,
) {
  return FutureBuilder<List<dynamic>>(
    future: apiService.getMenuItems(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(
          child: SizedBox(
            width: 100,
            height: 100,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      }

      if (!snapshot.hasData || snapshot.data!.isEmpty) {
       // print('No menu data or empty data');
        return const Center(
          child: Text('Loading menu...'),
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

      // Initialize keys for menu items
      _menuItemKeys.clear();
      for (int i = 0; i < mainItems.length; i++) {
        _menuItemKeys.add(GlobalKey());
      }

      return LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          
          // Calculate with more realistic item widths including spacing
          double totalItemsWidth = 0;
          for (var item in mainItems) {
            final title = langProvider.languageCode == 'en'
                ? (item['title_en'] ?? item['title_fa'])
                : (item['title_fa'] ?? item['title_en']);
            
            // Estimate width based on text length + padding + spacing
            double estimatedWidth = title.length * 9.0 + 80; // Increased base width
            
            // Special handling for known long items
            if (title.contains('PISHRO GAM KHODRO') || 
                title.contains('پیشرو گام خودرو') ||
                title.toLowerCase().contains('after sales')) {
              estimatedWidth = 300; // Increased for long items
            }
            
            totalItemsWidth += estimatedWidth;
          }
          
          // Determine how many items can fit with proper spacing
          int itemsToShow = mainItems.length;
          if (totalItemsWidth > availableWidth - 120) { // Reserve more space for "More" button
            // Calculate how many items actually fit
            double currentWidth = 0;
            itemsToShow = 0;
            for (var item in mainItems) {
              final title = langProvider.languageCode == 'en'
                  ? (item['title_en'] ?? item['title_fa'])
                  : (item['title_fa'] ?? item['title_en']);
              
              double itemWidth = title.length * 9.0 + 80;
              if (title.contains('PISHRO GAM KHODRO') || 
                  title.contains('پیشرو گام خودرو') ||
                  title.toLowerCase().contains('after sales')) {
                itemWidth = 300;
              }
              
              if (currentWidth + itemWidth < availableWidth - 120) {
                itemsToShow++;
                currentWidth += itemWidth;
              } else {
                break;
              }
            }
          }
          
          // Ensure at least 3 items are shown
          itemsToShow = itemsToShow.clamp(6, mainItems.length);
          if (itemsToShow > 6) {  // Keep at least 3 items visible
            itemsToShow = itemsToShow - 1;
          }
          final visibleItems = mainItems.take(itemsToShow).toList();
          final hiddenItems = mainItems.skip(itemsToShow).toList();

          return Row(
            key: _menuRowKey,
            mainAxisAlignment: MainAxisAlignment.start,
            textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
            children: [
              // Visible menu items
              ...visibleItems.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final hasSubmenu = menuItems.any((subItem) =>
                    subItem['parent_id'] == item['id']);
                final isHovered = hoveredMenuIndex == item['id'];

                return MouseRegion(
                  onEnter: (_) {
                    //print('Mouse enter: ${item['id']}');
                    if (hasSubmenu) {
                      _showDropdown(item['id'], index, menuItems);
                    }
                  },
                  child: _buildMenuItem(
                    context,
                    item,
                    hasSubmenu,
                    isHovered,
                    langProvider,
                    index,
                  ),
                );
              }),
              
              // More button with proper spacing
              if (hiddenItems.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 5.0), // Match menu item spacing
                  child: MouseRegion(
                    onEnter: (_) {
                     // print('Mouse enter: More');
                      _showMoreDropdown(hiddenItems);
                    },
                    child: Container(
                      constraints: const BoxConstraints(
                        minWidth: 70,
                        maxWidth: 110,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              langProvider.getText('More', 'بیشتر'),
                              style: TextStyle(
                                fontSize: langProvider.languageCode == 'en' ? 11 : 14, // Smaller for English
                                fontWeight: FontWeight.w600,
                                color: hoveredMenuIndex == -1
                                    ? const Color(0xff009999)
                                    : const Color(0xFF686869),
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              textAlign: TextAlign.center,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.keyboard_arrow_down,
                            size: 14,
                            color: hoveredMenuIndex == -1
                                ? const Color(0xff009999)
                                : const Color(0xFF686869),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              const Spacer(),
            ],
          );
        },
      );
    },
  );
}

  Widget _buildMenuItem(
  BuildContext context,
  Map<String, dynamic> item,
  bool hasSubmenu,
  bool isHovered,
  LanguageProvider langProvider,
  int index,
) {
  final title = langProvider.languageCode == 'en'
      ? (item['title_en'] ?? item['title_fa'])
      : (item['title_fa'] ?? item['title_en']);

  bool isSpecialItem = item['title_fa'] == 'ثبت شکایت' ||
      item['title_fa'] == 'اطلاعیه های فروش';
  
  // Check if it's a long text item that needs more width
  bool isLongTextItem = title.contains('PISHRO GAM KHODRO') || 
                        title.contains('پیشرو گام خودرو') ||
                        title.toLowerCase().contains('after sales') ||
                        title.contains('خدمات پس از فروش') ||
                        title.length > 20;

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8.0), // Add 16px total spacing between items
    child: InkWell(
      key: index < _menuItemKeys.length ? _menuItemKeys[index] : null,
      onTap: () {
        if (!hasSubmenu && item['route'] != null && item['route'] != '#') {
          if (item['is_external'] == true ||
              item['route'].toString().startsWith('http')) {
            _launchURL(item['route']);
          } else {
            context.go(item['route']);
          }
        }
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        constraints: BoxConstraints(
          minWidth: 80,  // Increased minimum width
          maxWidth: isLongTextItem 
              ? 280  // Increased for long text
              : (langProvider.languageCode == 'en' ? 220 : 180),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: isSpecialItem ? 12 : 10,  // Increased padding
          vertical: 8,
        ),
        decoration: BoxDecoration(
          color: isSpecialItem
              ? const Color(0xff009999).withOpacity(0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: isSpecialItem
              ? Border.all(color: const Color(0xff009999).withOpacity(0.3), width: 1)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: langProvider.languageCode == 'en' ? 11 : 14,
                  fontWeight: isSpecialItem ? FontWeight.w700 : FontWeight.w600,
                  color: isHovered || isSpecialItem
                      ? const Color(0xff009999)
                      : const Color(0xFF686869),
                ),
                overflow: TextOverflow.visible,
                maxLines: 1,
                softWrap: false,
                textAlign: TextAlign.center,
              ),
            ),
            if (hasSubmenu) ...[
              const SizedBox(width: 6),  // Increased spacing before arrow
              AnimatedRotation(
                turns: isHovered ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.keyboard_arrow_down,
                  size: 14,
                  color: isHovered
                      ? const Color(0xff009999)
                      : const Color(0xFF686869),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

  Widget _buildDropdownMenu(
    BuildContext context,
    Map<String, dynamic> parentItem,
    List<dynamic> subItems,
    LanguageProvider langProvider,
  ) {
    subItems.sort((a, b) {
      final aOrder = a['order_index'] ?? double.infinity;
      final bOrder = b['order_index'] ?? double.infinity;
      return aOrder.compareTo(bOrder);
    });

    final parentTitle = langProvider.languageCode == 'en'
        ? (parentItem['title_en'] ?? parentItem['title_fa'])
        : (parentItem['title_fa'] ?? parentItem['title_en']);

    return Material(
      elevation: 24,
      shadowColor: Colors.black.withOpacity(0.4),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 350,
        constraints: const BoxConstraints(
          maxHeight: 500,
          minHeight: 150,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              decoration: BoxDecoration(
                color: const Color(0xff009999).withOpacity(0.05),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                border: Border(
                  bottom: BorderSide(
                    color: const Color(0xff009999).withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _getIconForMenu(parentItem['title_en'], parentItem['title_fa']),
                    color: const Color(0xff009999),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      parentTitle,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF686869),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: subItems.length,
                itemBuilder: (context, index) {
                  return _buildDropdownItem(context, subItems[index], langProvider);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMoreDropdownMenu(List<dynamic> hiddenItems, LanguageProvider langProvider) {
    return Material(
      elevation: 24,
      shadowColor: Colors.black.withOpacity(0.4),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: 250,
        constraints: const BoxConstraints(
          maxHeight: 400,
          minHeight: 100,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListView.builder(
          shrinkWrap: true,
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: hiddenItems.length,
          itemBuilder: (context, index) {
            final item = hiddenItems[index];
            final title = langProvider.languageCode == 'en'
                ? (item['title_en'] ?? item['title_fa'])
                : (item['title_fa'] ?? item['title_en']);

            return InkWell(
              onTap: () {
                setState(() {
                  hoveredMenuIndex = null;
                  _isDropdownVisible = false;
                });
                _removeOverlay();

                if (item['route'] != '#' && item['route'] != null) {
                  if (item['is_external'] == true ||
                      item['route'].toString().startsWith('http')) {
                    _launchURL(item['route']);
                  } else {
                    context.go(item['route']);
                  }
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.grey.withOpacity(0.1),
                      width: 0.5,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style:  TextStyle(
                          
                          fontSize: langProvider.languageCode == 'en' ? 11 : 13,
                          color: Color(0xFF686869),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    if (item['is_external'] == true)
                      Icon(
                        Icons.open_in_new,
                        size: 14,
                        color: Colors.grey[400],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDropdownItem(
    BuildContext context,
    Map<String, dynamic> item,
    LanguageProvider langProvider,
  ) {
    final title = langProvider.languageCode == 'en'
        ? (item['title_en'] ?? item['title_fa'])
        : (item['title_fa'] ?? item['title_en']);

    return InkWell(
      onTap: () {
        setState(() {
          hoveredMenuIndex = null;
        });
        _removeOverlay();

        final route = item['route'];
        if (route != null && route != '#') {
          if (item['is_external'] == true ||
              route.toString().startsWith('http')) {
            _launchURL(route);
          } else if (route.toString().endsWith('.pdf')) {
            _launchURL(route);
          } else {
            context.go(route);
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Colors.grey.withOpacity(0.1),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xff009999).withOpacity(0.6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF686869),
                  fontWeight: FontWeight.w500,
                ),
                textAlign: langProvider.isRTL ? TextAlign.right : TextAlign.left,
              ),
            ),
            if (item['is_external'] == true) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.open_in_new,
                size: 14,
                color: Colors.grey[400],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(
    BuildContext context,
    LanguageProvider langProvider,
    bool isDesktop,
    bool isMobile,
  ) {
    return Row(
      children: [
        // Search button (hide on mobile)
        if (!isMobile)
          IconButton(
            icon: const Icon(Icons.search),
            color: const Color(0xFF686869),
            onPressed: () => _showSearchDialog(context, langProvider),
          ),
        // Language switcher for mobile
        if (isMobile)
          IconButton(
            icon: const Icon(Icons.language),
            color: const Color(0xff009999),
            onPressed: () => langProvider.toggleLanguage(),
            tooltip: langProvider.languageCode == 'en' ? 'فارسی' : 'English',
          ),
      ],
    );
  }

  void _openMobileDrawer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const MobileDrawer(),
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
              // TODO: Implement search functionality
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
                // TODO: Implement search functionality
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff009999),
                foregroundColor: Colors.white,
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
      //print('Error launching URL: $e');
    }
  }
}