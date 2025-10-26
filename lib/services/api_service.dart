import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ApiService {
  // CHANGE THIS TO YOUR SERVER URL
  // For local testing with XAMPP/WAMP: 
  // static const String baseUrl = 'http://localhost/pishrogam/backend';
  // or
  // static const String baseUrl = 'http://10.0.2.2/pishrogam/backend'; // For Android emulator
  
  // For production server:
  static const String baseUrl = 'https://pishrogamkhodro.com/backend'; // Replace with your actual server URL
  
  // Cache for frequently accessed data
  final Map<String, dynamic> _cache = {};
  final Map<String, DateTime> _cacheTimestamps = {};
  static const Duration cacheDuration = Duration(minutes: 5);

  // Headers for all requests
  Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Get menu items from PHP backend
  Future<List<dynamic>> getMenuItems() async {
    return _getCachedData('menu', () async {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/api/menu.php'),
          headers: headers,
        ).timeout(const Duration(seconds: 10));
        
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
        
        if (response.statusCode == 200) {
          final jsonData = json.decode(response.body);
          
          // Check if the response is wrapped in an object
          if (jsonData is Map<String, dynamic>) {
            // If it's wrapped like {"data": [...]} or {"menu": [...]}
            if (jsonData.containsKey('data')) {
              final data = jsonData['data'];
              if (data is List) {
                return data;
              }
            } else if (jsonData.containsKey('menu')) {
              final data = jsonData['menu'];
              if (data is List) {
                return data;
              }
            } else {
              // If it's a single object, wrap it in a list
              print('Single menu object received, wrapping in list');
              return [jsonData];
            }
          } else if (jsonData is List) {
            // If it's already a list
            print('Menu data received: ${jsonData.length} items');
            return jsonData;
          }
          
          // If we can't parse it properly, throw an error
          throw Exception('Unexpected response format: ${jsonData.runtimeType}');
        } else {
          print('Menu API error: ${response.statusCode}');
          throw Exception('Failed to load menu');
        }
      } catch (e) {
        print('Error fetching menu: $e');
        print('Falling back to mock data');
        return _getMockMenuItems();
      }
    });
  }

  // Get sliders from PHP backend
  Future<List<dynamic>> getSliders() async {
    try {
      // Try to fetch from the API endpoint
      final response = await http.get(
        Uri.parse('$baseUrl/api/sliders.php'),
        headers: headers,
      ).timeout(const Duration(seconds: 50));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Handle the new response format
        if (data is Map<String, dynamic> && data['success'] == true) {
          return data['data'] ?? [];
        } else if (data is List) {
          return data;
        } else {
          return data['data'] ?? [];
        }
      }
    } catch (e) {
      print('API error, using fallback data: $e');
    }
    
    // Fallback to static data if API fails
    return [
      {
        'image_url': '$baseUrl/images/sliders/12.jpg',
        'title_en': 'Welcome to Pishrogam Khodro',
        'title_fa': 'به پیشرو گام خودرو خوش آمدید',
        'subtitle_en': 'Your trusted automotive partner',
        'subtitle_fa': 'شریک قابل اعتماد شما در صنعت خودرو',
        'button_text_en': 'Explore Now',
        'button_text_fa': 'اکنون کاوش کنید',
        'button_link': '/inventory',
      },
      {
        'image_url': '$baseUrl/images/sliders/13.jpg',
        'title_en': 'Quality Vehicles',
        'title_fa': 'خودروهای با کیفیت',
        'subtitle_en': 'Browse our extensive collection',
        'subtitle_fa': 'مجموعه گسترده ما را مرور کنید',
        'button_text_en': 'View Inventory',
        'button_text_fa': 'مشاهده موجودی',
        'button_link': '/inventory',
      },
    ];
  }

  // Get vehicles with filters from PHP backend - UPDATED
  Future<Map<String, dynamic>> getVehicles({
  int page = 1,
  int limit = 12,
  String? brand,
  String? model,
  int? minPrice,
  int? maxPrice,
  int? minYear,
  int? maxYear,
  String? fuelType,
  String? transmission,
  String? stockStatus,
  bool? isFeatured,
  int? offset,
}) async {
  try {
    // Build query parameters for the new API
    final queryParams = <String, String>{};
    
    // Use 'featured' instead of 'is_featured' to match the PHP code
    if (isFeatured != null) {
      queryParams['featured'] = isFeatured.toString();
    }
    if (limit != null) {
      queryParams['limit'] = limit.toString();
    }
    if (offset != null) {
      queryParams['offset'] = offset.toString();
    } else if (page > 1) {
      // Calculate offset from page if not provided
      queryParams['offset'] = ((page - 1) * limit).toString();
    }
    
    // Add other filters if your API supports them
    if (brand != null) queryParams['brand'] = brand;
    if (model != null) queryParams['model'] = model;
    if (minPrice != null) queryParams['min_price'] = minPrice.toString();
    if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();
    if (minYear != null) queryParams['min_year'] = minYear.toString();
    if (maxYear != null) queryParams['max_year'] = maxYear.toString();
    if (fuelType != null) queryParams['fuel_type'] = fuelType;
    if (transmission != null) queryParams['transmission'] = transmission;
    if (stockStatus != null) queryParams['stock_status'] = stockStatus;

    final uri = Uri.parse('$baseUrl/api/vehicles.php').replace(
      queryParameters: queryParams.isNotEmpty ? queryParams : null,
    );
    
    print('Fetching vehicles from: $uri');
    
    final response = await http.get(
      uri,
      headers: headers,
    ).timeout(const Duration(seconds: 50));
    
    print('Vehicles API response status: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('Vehicles API response: $data');
      
      // Handle the response format
      if (data is Map<String, dynamic> && data['success'] == true) {
        final vehicles = data['data'] ?? [];
        final pagination = data['pagination'] ?? {};
        
        // Process each vehicle to ensure images are properly formatted
        final processedVehicles = vehicles.map((vehicle) {
          // Ensure images is a list
          if (vehicle['images'] == null) {
            vehicle['images'] = [];
          } else if (vehicle['images'] is! List) {
            vehicle['images'] = [];
          }
          
          return vehicle;
        }).toList();
        
        print('Vehicles loaded: ${processedVehicles.length} items');
        
        // Convert to the format expected by your UI
        return {
          'data': processedVehicles,
          'total': pagination['total'] ?? processedVehicles.length,
          'page': pagination['page'] ?? page,
          'totalPages': pagination['total_pages'] ?? 1,
          'pagination': pagination,
          'success': true,
        };
      } else {
        throw Exception(data['error'] ?? 'Failed to load vehicles');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: Failed to load vehicles');
    }
  } catch (e) {
    print('Error fetching vehicles: $e');
    return {
      'data': _getMockVehicles(),
      'total': 3,
      'page': page,
      'totalPages': 1,
      'success': false,
      'error': e.toString(),
    };
  }
}

// New method to get vehicle details
Future<Map<String, dynamic>> getVehicleDetails(int vehicleId) async {
  try {
    final uri = Uri.parse('$baseUrl/api/vehicles.php').replace(
      queryParameters: {'id': vehicleId.toString()},
    );
    
    print('Fetching vehicle details from: $uri');
    
    final response = await http.get(
      uri,
      headers: headers,
    ).timeout(const Duration(seconds: 30));
    
    print('Vehicle details API response status: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print('Vehicle details API response: $data');
      
      if (data is Map<String, dynamic> && data['success'] == true) {
        final vehicle = data['data'];
        
        if (vehicle != null) {
          // Ensure images is a list
          if (vehicle['images'] == null) {
            vehicle['images'] = [];
          } else if (vehicle['images'] is! List) {
            vehicle['images'] = [];
          }
          
          print('Vehicle details loaded for ID: $vehicleId');
          return {
            'success': true,
            'data': vehicle,
          };
        } else {
          throw Exception('Vehicle not found');
        }
      } else {
        throw Exception(data['error'] ?? 'Failed to load vehicle details');
      }
    } else {
      throw Exception('HTTP ${response.statusCode}: Failed to load vehicle details');
    }
  } catch (e) {
    print('Error fetching vehicle details: $e');
    // Return mock data for development
    return {
      'success': false,
      'error': e.toString(),
      'data': _getMockVehicleDetails(vehicleId),
    };
  }
}
Future<Map<String, dynamic>> getServiceById(String serviceId) async {
  try {
    final response = await http.get(
      Uri.parse('$baseUrl/services/$serviceId'),
    );

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load service');
    }
  } catch (e) {
    print('Error fetching service: $e');
    throw e;
  }
}
// Mock vehicle details for development/fallback
Map<String, dynamic> _getMockVehicleDetails(int vehicleId) {
  return {
    'id': vehicleId,
    'brand_en': 'Toyota',
    'brand_fa': 'تویوتا',
    'model_en': 'Camry',
    'model_fa': 'کمری',
    'year': 2023,
    'price': 35000.00,
    'mileage': 15000,
    'fuel_type_en': 'Gasoline',
    'fuel_type_fa': 'بنزین',
    'transmission_en': 'Automatic',
    'transmission_fa': 'اتوماتیک',
    'color_en': 'White',
    'color_fa': 'سفید',
    'description_en': 'Excellent condition, well maintained vehicle with full service history.',
    'description_fa': 'وضعیت عالی، خودروی نگهداری شده با تاریخچه سرویس کامل.',
    'features': [
      'Air Conditioning',
      'Power Steering',
      'ABS Brakes',
      'Airbags',
      'Electric Windows'
    ],
    'thumbnail_url': 'https://via.placeholder.com/400x300/cccccc/666666?text=Vehicle+Image',
    'is_featured': true,
    'is_active': true,
    'stock_status': 'available',
    'images': [
      {
        'id': 1,
        'url': 'https://via.placeholder.com/800x600/cccccc/666666?text=Exterior+1',
        'type': 'exterior',
        'is_primary': true,
        'order_index': 1
      },
      {
        'id': 2,
        'url': 'https://via.placeholder.com/800x600/cccccc/666666?text=Exterior+2',
        'type': 'exterior',
        'is_primary': false,
        'order_index': 2
      },
      {
        'id': 3,
        'url': 'https://via.placeholder.com/800x600/cccccc/666666?text=Interior+1',
        'type': 'interior',
        'is_primary': false,
        'order_index': 3
      },
      {
        'id': 4,
        'url': 'https://via.placeholder.com/800x600/cccccc/666666?text=Interior+2',
        'type': 'interior',
        'is_primary': false,
        'order_index': 4
      },
      {
        'id': 5,
        'url': 'https://via.placeholder.com/800x600/cccccc/666666?text=Top+View',
        'type': 'top',
        'is_primary': false,
        'order_index': 5
      }
    ],
    'created_at': '2024-01-15T10:30:00Z'
  };
}

  // Get single vehicle by ID - UPDATED
  Future<Map<String, dynamic>?> getVehicleById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/vehicle.php?id=$id'),
        headers: headers,
      ).timeout(const Duration(seconds: 50));
      
      print('Vehicle API response status: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Vehicle API response: $data');
        
        // Handle the new response format
        if (data is Map<String, dynamic> && data['success'] == true) {
          return data['data'];
        } else {
          throw Exception(data['error'] ?? 'Vehicle not found');
        }
      } else if (response.statusCode == 404) {
        print('Vehicle not found: $id');
        return null;
      } else {
        throw Exception('HTTP ${response.statusCode}: Failed to load vehicle details');
      }
    } catch (e) {
      print('Error fetching vehicle details: $e');
      // Return mock data for testing
      final vehicles = _getMockVehicles();
      for (var vehicle in vehicles) {
        if (vehicle['id'].toString() == id) {
          return vehicle;
        }
      }
      return null;
    }
  }

  // Get services from PHP backend
  Future<List<dynamic>> getServices() async {
    return _getCachedData('services', () async {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/api/services.php'),
          headers: headers,
        ).timeout(const Duration(seconds: 10));
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          
          // Handle both old and new response formats
          if (data is Map<String, dynamic>) {
            if (data['success'] == true) {
              return data['data'] ?? [];
            } else {
              return data['data'] ?? [];
            }
          } else if (data is List) {
            return data;
          }
          
          return [];
        } else {
          throw Exception('Failed to load services');
        }
      } catch (e) {
        print('Error fetching services: $e');
        return _getMockServices();
      }
    });
  }

  // Get page content
  Future<Map<String, dynamic>> getPageContent(String pageKey) async {
    return _getCachedData('page_$pageKey', () async {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/api/content.php?page=$pageKey'),
          headers: headers,
        ).timeout(const Duration(seconds: 10));
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          
          // Handle new response format
          if (data is Map<String, dynamic> && data['success'] == true) {
            return data['data'] ?? {};
          } else {
            return data['data'] ?? {};
          }
        } else {
          throw Exception('Failed to load page content');
        }
      } catch (e) {
        print('Error fetching page content: $e');
        return {};
      }
    });
  }

  // Get site settings from PHP backend
  Future<Map<String, dynamic>> getSiteSettings() async {
    return _getCachedData('settings', () async {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl/api/settings.php'),
          headers: headers,
        ).timeout(const Duration(seconds: 10));
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          
          // Handle new response format
          if (data is Map<String, dynamic> && data['success'] == true) {
            return data['data'] ?? {};
          } else {
            return data['data'] ?? {};
          }
        } else {
          throw Exception('Failed to load settings');
        }
      } catch (e) {
        print('Error fetching settings: $e');
        return _getMockSettings();
      }
    });
  }

  // Submit contact form
  Future<bool> submitContactForm(Map<String, dynamic> formData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/contact.php'),
        headers: headers,
        body: json.encode(formData),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      print('Error submitting contact form: $e');
      return false;
    }
  }

  // Book appointment
  Future<bool> bookAppointment(Map<String, dynamic> appointmentData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/appointment.php'),
        headers: headers,
        body: json.encode(appointmentData),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] ?? false;
      } else {
        return false;
      }
    } catch (e) {
      print('Error booking appointment: $e');
      return false;
    }
  }

  // Search functionality
  Future<Map<String, dynamic>> search(String query) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/search.php?q=${Uri.encodeComponent(query)}'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Handle new response format
        if (data is Map<String, dynamic> && data['success'] == true) {
          return data['data'] ?? {'vehicles': [], 'services': []};
        } else {
          return data;
        }
      } else {
        throw Exception('Search failed');
      }
    } catch (e) {
      print('Error searching: $e');
      return {'vehicles': [], 'services': []};
    }
  }

  // Cache helper method
  Future<T> _getCachedData<T>(String key, Future<T> Function() fetchFunction) async {
    final now = DateTime.now();
    
    // Check if data exists in cache and is still valid
    if (_cache.containsKey(key) && _cacheTimestamps.containsKey(key)) {
      final timestamp = _cacheTimestamps[key]!;
      if (now.difference(timestamp) < cacheDuration) {
        print('Returning cached data for: $key');
        return _cache[key] as T;
      }
    }
    
    // Fetch fresh data
    print('Fetching fresh data for: $key');
    final data = await fetchFunction();
    
    // Store in cache
    _cache[key] = data;
    _cacheTimestamps[key] = now;
    
        return data;
  }

  // Clear cache
  void clearCache() {
    _cache.clear();
    _cacheTimestamps.clear();
  }

  // Mock data methods (keep existing mock data)
  List<Map<String, dynamic>> _getMockMenuItems() {
    return [
      {
        'id': 1,
        'parent_id': null,
        'title_en': 'HOME',
        'title_fa': 'خانه',
        'route': '/',
        'icon': 'home',
        'order_index': 1,
        'is_active': true,
        'is_mega_menu': false,
        'is_external': false,
        'target': '_self',
        'badge_text': null,
        'badge_color': null,
        'column_position': 0
      },
      {
        'id': 2,
        'parent_id': null,
        'title_en': 'INVENTORY',
        'title_fa': 'موجودی',
        'route': '/inventory',
        'icon': 'directions_car',
        'order_index': 2,
        'is_active': true,
        'is_mega_menu': false,
        'is_external': false,
        'target': '_self',
        'badge_text': null,
        'badge_color': null,
        'column_position': 0
      },
      {
        'id': 3,
        'parent_id': null,
        'title_en': 'SERVICES',
        'title_fa': 'خدمات',
        'route': '/services',
        'icon': 'build',
        'order_index': 3,
        'is_active': true,
        'is_mega_menu': false,
        'is_external': false,
        'target': '_self',
        'badge_text': null,
        'badge_color': null,
        'column_position': 0
      },
      {
        'id': 4,
        'parent_id': null,
        'title_en': 'ABOUT',
        'title_fa': 'درباره ما',
        'route': '/about',
        'icon': 'info',
        'order_index': 4,
        'is_active': true,
        'is_mega_menu': false,
        'is_external': false,
        'target': '_self',
        'badge_text': null,
        'badge_color': null,
        'column_position': 0
      },
      {
        'id': 5,
        'parent_id': null,
        'title_en': 'CONTACT',
        'title_fa': 'تماس',
        'route': '/contact',
        'icon': 'phone',
        'order_index': 5,
        'is_active': true,
        'is_mega_menu': false,
        'is_external': false,
        'target': '_self',
        'badge_text': null,
        'badge_color': null,
        'column_position': 0
      },
    ];
  }

  List<Map<String, dynamic>> _getMockSliders() {
    return [
      {
        'id': 1,
        'title_en': 'Welcome to Pishro Gam Khodro',
        'title_fa': 'به پیشرو گام خودرو خوش آمدید',
        'subtitle_en': 'Your trusted automotive partner',
        'subtitle_fa': 'شریک قابل اعتماد خودرویی شما',
        'image_url': 'https://via.placeholder.com/1920x600/3ACBE8/FFFFFF',
        'button_text_en': 'View Inventory',
        'button_text_fa': 'مشاهده موجودی',
        'button_link': '/inventory',
        'is_active': true,
        'order_index': 1,
      },
      {
        'id': 2,
        'title_en': 'Quality Vehicles',
        'title_fa': 'خودروهای با کیفیت',
        'subtitle_en': 'Browse our extensive collection',
        'subtitle_fa': 'مجموعه گسترده ما را مرور کنید',
        'image_url': 'https://via.placeholder.com/1920x600/8B0000/FFFFFF',
        'button_text_en': 'View Inventory',
        'button_text_fa': 'مشاهده موجودی',
        'button_link': '/inventory',
        'is_active': true,
        'order_index': 2,
      },
    ];
  }

  List<Map<String, dynamic>> _getMockVehicles() {
    return [
      {
        'id': 1,
        'brand_en': 'Toyota',
        'brand_fa': 'تویوتا',
        'model_en': 'Camry',
        'model_fa': 'کمری',
        'year': 2024,
        'price': 35000.0,
        'thumbnail_url': 'https://via.placeholder.com/400x300/3ACBE8/FFFFFF',
        'is_featured': true,
        'is_active': true,
        'fuel_type': 'Gasoline',
        'transmission': 'Automatic',
        'mileage': 15000,
        'color_en': 'White',
        'color_fa': 'سفید',
        'stock_status': 'available',
        'description_en': 'Reliable and efficient sedan',
        'description_fa': 'سدان قابل اعتماد و کارآمد',
        'images': [
          {
            'url': 'https://via.placeholder.com/800x600/3ACBE8/FFFFFF',
            'type': 'exterior',
            'is_primary': true,
            'order_index': 1
          },
          {
            'url': 'https://via.placeholder.com/800x600/8B0000/FFFFFF',
            'type': 'interior',
            'is_primary': false,
            'order_index': 2
          },
          {
            'url': 'https://via.placeholder.com/800x600/686869/FFFFFF',
            'type': 'top',
            'is_primary': false,
            'order_index': 3
          }
        ]
      },
      {
        'id': 2,
        'brand_en': 'Honda',
        'brand_fa': 'هوندا',
        'model_en': 'Civic',
        'model_fa': 'سیویک',
        'year': 2023,
        'price': 28000.0,
        'thumbnail_url': 'https://via.placeholder.com/400x300/8B0000/FFFFFF',
        'is_featured': true,
        'is_active': true,
        'fuel_type': 'Gasoline',
        'transmission': 'Manual',
        'mileage': 25000,
        'color_en': 'Red',
        'color_fa': 'قرمز',
        'stock_status': 'available',
        'description_en': 'Sporty and fuel-efficient',
        'description_fa': 'اسپرت و کم مصرف',
        'images': [
          {
            'url': 'https://via.placeholder.com/800x600/8B0000/FFFFFF',
            'type': 'exterior',
            'is_primary': true,
            'order_index': 1
          },
          {
            'url': 'https://via.placeholder.com/800x600/3ACBE8/FFFFFF',
            'type': 'interior',
            'is_primary': false,
            'order_index': 2
          }
        ]
      },
      {
        'id': 3,
        'brand_en': 'BMW',
        'brand_fa': 'بی‌ام‌و',
        'model_en': 'X5',
        'model_fa': 'ایکس۵',
        'year': 2024,
        'price': 65000.0,
        'thumbnail_url': 'https://via.placeholder.com/400x300/686869/FFFFFF',
        'is_featured': false,
        'is_active': true,
        'fuel_type': 'Gasoline',
        'transmission': 'Automatic',
        'mileage': 8000,
        'color_en': 'Black',
        'color_fa': 'مشکی',
        'stock_status': 'available',
        'description_en': 'Luxury SUV with premium features',
        'description_fa': 'شاسی‌بلند لوکس با امکانات پریمیوم',
        'images': [
          {
            'url': 'https://via.placeholder.com/800x600/686869/FFFFFF',
            'type': 'exterior',
            'is_primary': true,
            'order_index': 1
          },
          {
            'url': 'https://via.placeholder.com/800x600/3ACBE8/FFFFFF',
            'type': 'interior',
            'is_primary': false,
            'order_index': 2
          },
          {
            'url': 'https://via.placeholder.com/800x600/8B0000/FFFFFF',
            'type': 'top',
            'is_primary': false,
            'order_index': 3
          }
        ]
      },
    ];
  }

  List<Map<String, dynamic>> _getMockServices() {
    return [
      {
        'id': 1,
        'title_en': 'Oil Change',
        'title_fa': 'تعویض روغن',
        'description_en': 'Professional oil change service with high-quality oil',
        'description_fa': 'سرویس تعویض روغن حرفه‌ای با روغن باکیفیت',
        'price': 50.0,
        'duration': 30,
        'is_active': true,
        'category_en': 'Maintenance',
        'category_fa': 'نگهداری',
        'icon': 'build',
      },
      {
        'id': 2,
        'title_en': 'Brake Service',
        'title_fa': 'سرویس ترمز',
        'description_en': 'Complete brake system inspection and repair',
        'description_fa': 'بازرسی و تعمیر کامل سیستم ترمز',
        'price': 150.0,
        'duration': 90,
        'is_active': true,
        'category_en': 'Safety',
        'category_fa': 'ایمنی',
        'icon': 'security',
      },
      {
        'id': 3,
        'title_en': 'Engine Diagnostics',
        'title_fa': 'عیب‌یابی موتور',
        'description_en': 'Advanced computer diagnostics for engine problems',
        'description_fa': 'عیب‌یابی کامپیوتری پیشرفته برای مشکلات موتور',
        'price': 100.0,
        'duration': 60,
        'is_active': true,
        'category_en': 'Diagnostics',
        'category_fa': 'عیب‌یابی',
        'icon': 'computer',
      },
      {
        'id': 4,
        'title_en': 'Tire Replacement',
        'title_fa': 'تعویض لاستیک',
        'description_en': 'Professional tire installation and balancing',
        'description_fa': 'نصب و بالانس حرفه‌ای لاستیک',
        'price': 200.0,
        'duration': 45,
        'is_active': true,
        'category_en': 'Tires',
        'category_fa': 'لاستیک',
        'icon': 'tire_repair',
      },
    ];
  }

  Map<String, dynamic> _getMockSettings() {
    return {
      'site_name_en': 'Pishrogam Khodro',
      'site_name_fa': 'پیشرو گام خودرو',
      'phone': '+98 21 1234 5678',
      'mobile': '+98 912 345 6789',
      'email': 'info@pishrogamkhodro.com',
      'address_en': 'Tehran, Iran',
      'address_fa': 'تهران، ایران',
      'working_hours_en': 'Saturday - Thursday: 8:00 AM - 6:00 PM',
      'working_hours_fa': 'شنبه تا پنج‌شنبه: ۸:۰۰ تا ۱۸:۰۰',
      'social_media': {
        'instagram': 'https://instagram.com/pishrogamkhodro',
        'telegram': 'https://t.me/pishrogamkhodro',
        'whatsapp': '+98 912 345 6789',
      },
      'company_description_en': 'Your trusted automotive partner in Iran',
      'company_description_fa': 'شریک قابل اعتماد خودرویی شما در ایران',
      'logo_url': '$baseUrl/images/logo.png',
      'favicon_url': '$baseUrl/images/favicon.ico',
    };
  }
}