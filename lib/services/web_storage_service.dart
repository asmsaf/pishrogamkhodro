import 'dart:html' as html;

class WebStorageService {
  static void setItem(String key, String value) {
    html.window.localStorage[key] = value;
  }
  
  static String? getItem(String key) {
    return html.window.localStorage[key];
  }
  
  static void removeItem(String key) {
    html.window.localStorage.remove(key);
  }
  
  static void clear() {
    html.window.localStorage.clear();
  }
}