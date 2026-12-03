import 'dart:ui_web' as ui_web;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

class WebNetworkImage extends StatelessWidget {
  final String imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;

  const WebNetworkImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (!kIsWeb) {
      return Image.network(
        imageUrl,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, color: Colors.white54, size: 32),
        ),
      );
    }

    final viewType = 'img-${imageUrl.hashCode}-${fit.name}';

    // Regista uma tag <img> nativa do navegador (ignora bloqueio CORS do CanvasKit)
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final img = web.document.createElement('img') as web.HTMLImageElement;
      img.src = imageUrl;
      img.style.width = '100%';
      img.style.height = '100%';
      img.style.objectFit = fit == BoxFit.contain ? 'contain' : 'cover';
      img.style.pointerEvents = 'none'; // Permite clicar no card normalmente
      return img;
    });

    return SizedBox(
      width: width,
      height: height,
      child: HtmlElementView(viewType: viewType),
    );
  }
}