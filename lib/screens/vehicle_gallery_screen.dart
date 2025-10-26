import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import '../providers/language_provider.dart';
import '../widgets/custom_navbar.dart';
import '../widgets/footer.dart';

class VehicleGalleryScreen extends StatefulWidget {
  final Map<String, dynamic> vehicle;

  const VehicleGalleryScreen({
    super.key,
    required this.vehicle,
  });

  @override
  State<VehicleGalleryScreen> createState() => _VehicleGalleryScreenState();
}

class _VehicleGalleryScreenState extends State<VehicleGalleryScreen> {
  String _selectedTab = 'all'; // 'all', 'exterior', 'interior'
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _getFilteredImages() {
    final images = widget.vehicle['images'] as List<dynamic>?;
    if (images == null) return [];

    if (_selectedTab == 'all') {
      return images.cast<Map<String, dynamic>>().toList();
    } else if (_selectedTab == 'exterior') {
      return images
          .where((img) => ['exterior', 'side', 'front', 'rear', 'top'].contains(img['type']))
          .cast<Map<String, dynamic>>()
          .toList();
    } else {
      return images
          .where((img) => img['type'] == 'interior')
          .cast<Map<String, dynamic>>()
          .toList();
    }
  }

  void _showImagePopup(BuildContext context, String imageUrl, int index, List<Map<String, dynamic>> images) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (BuildContext context) {
        return ImagePopupViewer(
          images: images,
          initialIndex: index,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final langProvider = Provider.of<LanguageProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth > 1200;
    final isTablet = screenWidth > 768 && screenWidth <= 1200;

    final filteredImages = _getFilteredImages();

    // Determine grid columns based on screen size
    int crossAxisCount;
    if (isDesktop) {
      crossAxisCount = 4;
    } else if (isTablet) {
      crossAxisCount = 3;
    } else {
      crossAxisCount = 2;
    }

    return Directionality(
      textDirection: langProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        body: Column(
          children: [
            // Fixed Navbar with back button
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
              child: Stack(
                children: [
                  const CustomNavbar(),
                  // Back button overlay
                ],
              ),
            ),
            // Main Content
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Column(
                  children: [
                    // Header Section
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        vertical: isDesktop ? 60 : 40,
                        horizontal: isDesktop ? 80 : 20,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context).primaryColor.withOpacity(0.1),
                            Colors.white,
                          ],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            '${widget.vehicle['year']} ${langProvider.getText(widget.vehicle['brand_en'], widget.vehicle['brand_fa'])} ${langProvider.getText(widget.vehicle['model_en'], widget.vehicle['model_fa'])}',
                            style: TextStyle(
                              fontSize: isDesktop ? 32 : 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            langProvider.getText('Photos & Views', 'تصاویر و نماها'),
                            style: TextStyle(
                              fontSize: isDesktop ? 48 : 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.black,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    // Tab Selection
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildTab(
                            context,
                            langProvider,
                            'exterior',
                            langProvider.getText('Exterior', 'بیرونی'),
                          ),
                          const SizedBox(width: 40),
                          _buildTab(
                            context,
                            langProvider,
                            'interior',
                            langProvider.getText('Interior', 'درونی'),
                          ),
                        ],
                      ),
                    ),

                    // Image Grid
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: isDesktop ? 1400 : double.infinity,
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal: isDesktop ? 40 : 20,
                        vertical: 20,
                      ),
                      child: filteredImages.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(40.0),
                                child: Text(
                                  langProvider.getText(
                                    'No images available',
                                    'تصویری موجود نیست',
                                  ),
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: crossAxisCount,
                                childAspectRatio: 1.3,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 20,
                              ),
                              itemCount: filteredImages.length,
                              itemBuilder: (context, index) {
                                final image = filteredImages[index];
                                return _buildImageCard(
                                  context,
                                  image['url'],
                                  index,
                                  filteredImages,
                                );
                              },
                            ),
                    ),

                    const SizedBox(height: 40),
                    const Footer(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, LanguageProvider langProvider, String tabId, String label) {
    final isSelected = _selectedTab == tabId || (_selectedTab == 'all');
    
    return InkWell(
      onTap: () {
        setState(() {
          if (_selectedTab == tabId) {
            _selectedTab = 'all';
          } else {
            _selectedTab = tabId;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected ? const Color(0xff009999) : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? const Color(0xff009999) : Colors.grey[700],
          ),
        ),
      ),
    );
  }

  Widget _buildImageCard(BuildContext context, String? imageUrl, int index, List<Map<String, dynamic>> images) {
    return InkWell(
      onTap: () => _showImagePopup(context, imageUrl ?? '', index, images),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: _buildNetworkImage(imageUrl),
        ),
      ),
    );
  }

  Widget _buildNetworkImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: Center(
          child: Icon(
            Icons.directions_car,
            size: 60,
            color: Colors.grey[400],
          ),
        ),
      );
    }

    return kIsWeb
        ? Image.network(
            imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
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
                color: Colors.grey[200],
                child: Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.grey[400],
                  ),
                ),
              );
            },
          )
        : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            placeholder: (context, url) => Container(
              color: Colors.grey[200],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[200],
              child: Center(
                child: Icon(
                  Icons.broken_image,
                  size: 50,
                  color: Colors.grey[400],
                ),
              ),
            ),
          );
  }
}

// Image Popup Viewer with swipe navigation
class ImagePopupViewer extends StatefulWidget {
  final List<Map<String, dynamic>> images;
  final int initialIndex;

  const ImagePopupViewer({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<ImagePopupViewer> createState() => _ImagePopupViewerState();
}

class _ImagePopupViewerState extends State<ImagePopupViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          // Image viewer
          Center(
            child: Container(
              constraints: const BoxConstraints(
                maxWidth: 1200,
                maxHeight: 800,
              ),
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemCount: widget.images.length,
                itemBuilder: (context, index) {
                  return _buildImage(widget.images[index]['url']);
                },
              ),
            ),
          ),
          // Close button
          Positioned(
            top: 10,
            right: 10,
            child: IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: Colors.white, size: 32),
              style: IconButton.styleFrom(
                backgroundColor: Colors.black54,
              ),
            ),
          ),
          // Navigation arrows (for desktop)
          if (widget.images.length > 1 && MediaQuery.of(context).size.width > 768) ...[
            Positioned(
              left: 20,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: _currentIndex > 0
                      ? () {
                          _pageController.previousPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 32),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                ),
              ),
            ),
            Positioned(
              right: 20,
              top: 0,
              bottom: 0,
              child: Center(
                child: IconButton(
                  onPressed: _currentIndex < widget.images.length - 1
                      ? () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        }
                      : null,
                  icon: const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 32),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black54,
                  ),
                ),
              ),
            ),
          ],
          // Image counter
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_currentIndex + 1} / ${widget.images.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: Colors.grey[900],
        child: const Center(
          child: Icon(
            Icons.broken_image,
            size: 100,
            color: Colors.grey,
          ),
        ),
      );
    }

    return kIsWeb
        ? Image.network(
            imageUrl,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                color: Colors.grey[900],
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                    color: Colors.white,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: Colors.grey[900],
                child: const Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 100,
                    color: Colors.grey,
                  ),
                ),
              );
            },
          )
        : CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            placeholder: (context, url) => Container(
              color: Colors.grey[900],
              child: const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[900],
              child: const Center(
                child: Icon(
                  Icons.broken_image,
                  size: 100,
                  color: Colors.grey,
                ),
              ),
            ),
          );
  }
}