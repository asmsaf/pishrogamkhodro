// web/flutter_bootstrap.js
// This file customizes Flutter web initialization

// Wait for Flutter to be ready
if (window._flutter) {
  const originalLoad = window._flutter.loader.load;
  
  window._flutter.loader.load = function(options) {
    options = options || {};
    
    // Force HTML renderer and configure fonts
    options.config = options.config || {};
    options.config.renderer = 'html';
    options.config.fontFallbackBaseUrl = 'assets/fonts/';
    
    // Disable external font loading
    options.config.canvasKitBaseUrl = 'canvaskit/';
    options.config.canvasKitVariant = 'auto';
    
    return originalLoad.call(this, options);
  };
}