import 'package:flutter/material.dart';
import 'dart:html' as html;
import 'dart:ui' as ui;

class EnamadBadge extends StatefulWidget {
  const EnamadBadge({super.key});

  @override
  State<EnamadBadge> createState() => _EnamadBadgeState();
}

class _EnamadBadgeState extends State<EnamadBadge> {
  final String viewType = 'enamad-badge-view';
  bool _registered = false;

  @override
  void initState() {
    super.initState();
    _registerViewFactory();
  }

  void _registerViewFactory() {
    if (_registered) return;
    
    try {
      // ignore: undefined_prefixed_name
      ui.platformViewRegistry.registerViewFactory(
        viewType,
        (int viewId) {
          final div = html.DivElement()
            ..style.width = '100%'
            ..style.height = '100%';

          final anchor = html.AnchorElement()
            ..href = 'https://trustseal.enamad.ir/?id=654074&Code=JcuqYBVfwJujbp9ixPFXwIgw5UdySI2I'
            ..target = '_blank'
            ..rel = 'noopener noreferrer'
            ..setAttribute('referrerpolicy', 'origin')
            ..style.display = 'block'
            ..style.width = '100%'
            ..style.height = '100%';

          final img = html.ImageElement()
            ..src = 'https://trustseal.enamad.ir/logo.aspx?id=654074&Code=JcuqYBVfwJujbp9ixPFXwIgw5UdySI2I'
            ..alt = 'enamad'
            ..setAttribute('referrerpolicy', 'origin')
            ..setAttribute('code', 'JcuqYBVfwJujbp9ixPFXwIgw5UdySI2I')
            ..style.cursor = 'pointer'
            ..style.width = '100%'
            ..style.height = '100%'
            ..style.objectFit = 'contain';

          anchor.append(img);
          div.append(anchor);

          return div;
        },
      );
      _registered = true;
    } catch (e) {
      debugPrint('Error registering enamad view: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: HtmlElementView(
          viewType: viewType,
        ),
      ),
    );
  }
}