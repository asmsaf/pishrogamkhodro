import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:html' as html;

class SEOHelper {
  static void updateMetaTags({
    required String title,
    required String description,
    String? keywords,
    String? imageUrl,
    String? url,
  }) {
    if (kIsWeb) {
      // Update title
      html.document.title = title;
      
      // Update meta description
      final metaDesc = html.document.querySelector('meta[name="description"]');
      if (metaDesc != null) {
        metaDesc.setAttribute('content', description);
      }
      
      // Update keywords if provided
      if (keywords != null) {
        final metaKeywords = html.document.querySelector('meta[name="keywords"]');
        if (metaKeywords != null) {
          metaKeywords.setAttribute('content', keywords);
        }
      }
      
      // Update Open Graph title
      final ogTitle = html.document.querySelector('meta[property="og:title"]');
      if (ogTitle != null) {
        ogTitle.setAttribute('content', title);
      }
      
      // Update Open Graph description
      final ogDesc = html.document.querySelector('meta[property="og:description"]');
      if (ogDesc != null) {
        ogDesc.setAttribute('content', description);
      }
      
      // Update Open Graph image
      if (imageUrl != null) {
        final ogImage = html.document.querySelector('meta[property="og:image"]');
        if (ogImage != null) {
          ogImage.setAttribute('content', imageUrl);
        }
      }
      
      // Update Open Graph URL
      if (url != null) {
        final ogUrl = html.document.querySelector('meta[property="og:url"]');
        if (ogUrl != null) {
          ogUrl.setAttribute('content', url);
        }
        
        // Update canonical URL
        var canonical = html.document.querySelector('link[rel="canonical"]') as html.LinkElement?;
        if (canonical != null) {
          canonical.href = url;
        }
      }
      
      // Update Twitter card
      final twitterTitle = html.document.querySelector('meta[property="twitter:title"]');
      if (twitterTitle != null) {
        twitterTitle.setAttribute('content', title);
      }
      
      final twitterDesc = html.document.querySelector('meta[property="twitter:description"]');
      if (twitterDesc != null) {
        twitterDesc.setAttribute('content', description);
      }
      
      if (imageUrl != null) {
        final twitterImage = html.document.querySelector('meta[property="twitter:image"]');
        if (twitterImage != null) {
          twitterImage.setAttribute('content', imageUrl);
        }
      }
    }
  }
  
  static void setCanonicalUrl(String url) {
    if (kIsWeb) {
      var canonical = html.document.querySelector('link[rel="canonical"]') as html.LinkElement?;
      if (canonical != null) {
        canonical.href = url;
      } else {
        canonical = html.LinkElement()
          ..rel = 'canonical'
          ..href = url;
        html.document.head?.append(canonical);
      }
    }
  }
}