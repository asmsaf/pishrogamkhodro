import 'package:flutter/material.dart';

class ContentProvider extends ChangeNotifier {
  final Map<String, dynamic> _pageContent = {};
  bool _isLoading = false;

  Map<String, dynamic> get pageContent => _pageContent;
  bool get isLoading => _isLoading;

  void setPageContent(String page, Map<String, dynamic> content) {
    _pageContent[page] = content;
    notifyListeners();
  }

  Map<String, dynamic>? getPageContent(String page) {
    return _pageContent[page];
  }

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}