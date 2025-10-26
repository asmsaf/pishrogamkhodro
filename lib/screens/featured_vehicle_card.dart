import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../providers/language_provider.dart';
import '../screens/vehicle_gallery_screen.dart';

class FeaturedVehicleCard extends StatefulWidget {
  final Map<String, dynamic> vehicle;
  final bool isRTL;
  final int index;

  const FeaturedVehicleCard({
    super.key,
    required this.vehicle,
    required this.isRTL,
    required this.index,
  });

  @override
  State<FeaturedVehicleCard> createState() => _FeaturedVehicleCardState();
}

class _FeaturedVehicleCardState extends State<FeaturedVehicleCard> {
  int _mainImageIndex = 0;
  int _topViewIndex = 0;
  int _interiorIndex = 0;
  bool _isTopViewHovered = false;
  bool _isInteriorHovered = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1200;
    final isTablet = screenWidth > 768 && screenWidth <= 1200;
    
    // In English: image on left (index even), content on right
    // In Farsi: image on right (index even), content on left
    final bool imageOnLeft = widget.isRTL ? (widget.index % 2 != 0) : (widget.index % 2 == 0);

    if (!isDesktop && !isTablet) {
      return _buildMobileLayout(context);
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.zero,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: imageOnLeft
            ? [
                Expanded(flex: 1, child: _buildCarImageSlider(context)),
                Expanded(flex: 1, child: _buildContentSection(context)),
              ]
            : [
                Expanded(flex: 1, child: _buildContentSection(context)),
                Expanded(flex: 1, child: _buildCarImageSlider(context)),
              ],
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Container(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          _buildCarImageSlider(context),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildContentSection(context),
          ),
        ],
      ),
    );
  }

  // Get images by type from the vehicle_images table
  List<Map<String, dynamic>> _getMainImages() {
    print('=== DEBUG: Getting main images ===');
    final images = widget.vehicle['images'] as List<dynamic>?;
    print('Raw images from vehicle: $images');
    
    if (images == null) {
      print('Images is null');
      return [];
    }
    
    // Get exterior, side, and other main view images
    final mainImages = images
        .where((img) => ['exterior', 'side', 'front', 'rear'].contains(img['type']))
        .cast<Map<String, dynamic>>()
        .toList();
        
    print('Filtered main images: $mainImages');
    return mainImages;
  }

  List<Map<String, dynamic>> _getImagesByType(String type) {
    print('=== DEBUG: Getting images by type: $type ===');
    final images = widget.vehicle['images'] as List<dynamic>?;
    print('Raw images: $images');
    
    if (images == null) {
      print('Images is null for type $type');
      return [];
    }
    
    final filteredImages = images
        .where((img) => img['type'] == type)
        .cast<Map<String, dynamic>>()
        .toList();
        
    print('Filtered images for type $type: $filteredImages');
    return filteredImages;
  }

  // Main car image slider (larger, full-size vehicle photos)
  Widget _buildCarImageSlider(context) {
    print('=== DEBUG: Building car image slider ===');
    print('Vehicle data: ${widget.vehicle}');
    print('Vehicle images: ${widget.vehicle['images']}');
    
    final mainImages = _getMainImages().toList(); // Convert to modifiable list
    print('Main images found: ${mainImages.length}');
    print('Main images: $mainImages');
    
    // Fallback to thumbnail if no main images
    if (mainImages.isEmpty && widget.vehicle['thumbnail_url'] != null) {
      mainImages.add({
        'url': widget.vehicle['thumbnail_url'],
        'type': 'thumbnail'
      });
    }

    return Container(
      height: 610,
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            spreadRadius: 3,
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          mainImages.isNotEmpty
              ? CarouselSlider(
                  options: CarouselOptions(
                    height: 610,
                    viewportFraction: 1.0,
                    enableInfiniteScroll: mainImages.length > 1,
                    autoPlay: mainImages.length > 1,
                    autoPlayInterval: const Duration(seconds: 4),
                    onPageChanged: (index, reason) {
                      setState(() {
                        _mainImageIndex = index;
                      });
                    },
                  ),
                  items: mainImages.map((image) {
                    return _buildNetworkImage(
                      image['url'],
                      width: double.infinity,
                      height: 610,
                      fit: BoxFit.cover,
                    );
                  }).toList(),
                )
              : _buildPlaceholderImage(height: 610),
          // Image indicators
          if (mainImages.length > 1)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: mainImages.asMap().entries.map((entry) {
                  return Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _mainImageIndex == entry.key
                          ? Colors.white
                          : Colors.white.withOpacity(0.4),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  // Content section with two cards (top view + interior view)
  Widget _buildContentSection(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    
    return Column(
      children: [
        // Top card: Top/Exterior view with title
        _buildTopViewSlider(context, langProvider),
        // Bottom card: Interior view with description
        _buildInteriorSlider(context, langProvider),
      ],
    );
  }

  // Top view slider (overhead/aerial view of car)
  Widget _buildTopViewSlider(BuildContext context, LanguageProvider langProvider) {
    final topImages = _getImagesByType('top');
    
    // Fallback to exterior images if no top images
    if (topImages.isEmpty) {
      final exteriorImages = _getImagesByType('exterior');
      topImages.addAll(exteriorImages);
    }
    
    // Final fallback to thumbnail
    if (topImages.isEmpty && widget.vehicle['thumbnail_url'] != null) {
      topImages.add({
        'url': widget.vehicle['thumbnail_url'],
        'type': 'thumbnail'
      });
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isTopViewHovered = true),
      onExit: (_) => setState(() => _isTopViewHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isTopViewHovered = true),
        onTapUp: (_) => setState(() => _isTopViewHovered = false),
        onTapCancel: () => setState(() => _isTopViewHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: 305,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Image slider
              topImages.isNotEmpty
                  ? CarouselSlider(
                      options: CarouselOptions(
                        height: 305,
                        viewportFraction: 1.0,
                        enableInfiniteScroll: topImages.length > 1,
                        autoPlay: topImages.length > 1,
                        autoPlayInterval: const Duration(seconds: 5),
                        onPageChanged: (index, reason) {
                          setState(() {
                            _topViewIndex = index;
                          });
                        },
                      ),
                      items: topImages.map((image) {
                        return _buildNetworkImage(
                          image['url'],
                          width: double.infinity,
                          height: 305,
                          fit: BoxFit.cover,
                        );
                      }).toList(),
                    )
                  : _buildPlaceholderImage(height: 305),
              // Gradient overlay with hover effect
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(_isTopViewHovered ? 0.03 : 0.3),
                      Colors.black.withOpacity(_isTopViewHovered ? 0.05 : 0.7),
                    ],
                  ),
                ),
              ),
              // "Exterior View" badge
              Positioned(
                top: 12,
                left: widget.isRTL ? null : 12,
                right: widget.isRTL ? 12 : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xff009999),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    langProvider.getText('Exterior View', 'نمای بیرونی'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              // Image indicators
              if (topImages.length > 1)
                Positioned(
                  top: 12,
                  left: widget.isRTL ? 12 : null,
                  right: widget.isRTL ? null : 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: topImages.asMap().entries.map((entry) {
                      return Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _topViewIndex == entry.key
                              ? Colors.white
                              : Colors.white.withOpacity(0.4),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              // Title section over image
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: widget.isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      langProvider.getText(
                        'Modern And Practical Design',
                        'طراحی مدرن و کاربردی',
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VehicleGalleryScreen(
                              vehicle: widget.vehicle,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white, width: 1.5),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        langProvider.getText('Read More', 'اطلاعات بیشتر'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Interior slider
  Widget _buildInteriorSlider(BuildContext context, LanguageProvider langProvider) {
    final interiorImages = _getImagesByType('interior');

    return MouseRegion(
      onEnter: (_) => setState(() => _isInteriorHovered = true),
      onExit: (_) => setState(() => _isInteriorHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isInteriorHovered = true),
        onTapUp: (_) => setState(() => _isInteriorHovered = false),
        onTapCancel: () => setState(() => _isInteriorHovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          height: 305,
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                spreadRadius: 2,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Image slider
              interiorImages.isNotEmpty
                  ? CarouselSlider(
                      options: CarouselOptions(
                        height: 305,
                        viewportFraction: 1.0,
                        enableInfiniteScroll: interiorImages.length > 1,
                        autoPlay: interiorImages.length > 1,
                        autoPlayInterval: const Duration(seconds: 5),
                        onPageChanged: (index, reason) {
                          setState(() {
                            _interiorIndex = index;
                          });
                                        },
                      ),
                      items: interiorImages.map((image) {
                        return _buildNetworkImage(
                          image['url'],
                          width: double.infinity,
                          height: 305,
                          fit: BoxFit.cover,
                        );
                      }).toList(),
                    )
                  : _buildPlaceholderImage(height: 305, icon: Icons.event_seat),
              // Gradient overlay with hover effect
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(_isInteriorHovered ? 0.03 : 0.3),
                      Colors.black.withOpacity(_isInteriorHovered ? 0.05 : 0.7),
                    ],
                  ),
                ),
              ),
              // "Interior View" badge
              Positioned(
                top: 12,
                left: widget.isRTL ? null : 12,
                right: widget.isRTL ? 12 : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xff009999),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    langProvider.getText('Interior View', 'نمای درونی'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              // Image indicators
              if (interiorImages.length > 1)
                Positioned(
                  top: 12,
                  left: widget.isRTL ? 12 : null,
                  right: widget.isRTL ? null : 12,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: interiorImages.asMap().entries.map((entry) {
                      return Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _interiorIndex == entry.key
                              ? Colors.white
                              : Colors.white.withOpacity(0.4),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              // Title section over image
              Positioned(
                bottom: 16,
                left: 16,
                right: 16,
                child: Column(
                  crossAxisAlignment: widget.isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      langProvider.getText(
                        'Comfortable Interior',
                        'فضای داخلی راحت',
                      ),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VehicleGalleryScreen(
                              vehicle: widget.vehicle,
                            ),
                          ),
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white, width: 1.5),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      child: Text(
                        langProvider.getText('Read More', 'اطلاعات بیشتر'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper method to build network images with error handling
  Widget _buildNetworkImage(String? imageUrl, {
    required double width,
    required double height,
    required BoxFit fit,
  }) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return _buildPlaceholderImage(height: height);
    }

    return kIsWeb
        ? Image.network(
            imageUrl,
            width: width,
            height: height,
            fit: fit,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                width: width,
                height: height,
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
              return _buildPlaceholderImage(height: height);
            },
          )
        : CachedNetworkImage(
            imageUrl: imageUrl,
            width: width,
            height: height,
            fit: fit,
            placeholder: (context, url) => Container(
              width: width,
              height: height,
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => _buildPlaceholderImage(height: height),
          );
  }

  Widget _buildPlaceholderImage({double? height, IconData? icon}) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.grey[200],
      child: Center(
        child: Icon(
          icon ?? Icons.directions_car,
          size: 60,
          color: Colors.grey[400],
        ),
      ),
    );
  }
}