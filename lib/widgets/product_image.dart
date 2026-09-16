import 'dart:io';

import 'package:flutter/material.dart';

/// Renders a product or banner image securely from an HTTPS URL or local file.
///
/// Rejects insecure `http://` URLs and guards both network and local file
/// rendering with error builders to prevent uncaught image codec exceptions.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.imagePath,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.placeholderIconSize = 32,
    this.borderRadius,
  });

  final String imagePath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final double placeholderIconSize;
  final BorderRadius? borderRadius;

  /// Returns true only when [value] is a valid `https://` URL with a host.
  static bool isValidHttpsUrl(String value) {
    final trimmed = value.trim();
    final uri = Uri.tryParse(trimmed);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty;
  }

  static bool _isAnyHttpUrl(String value) {
    final scheme = Uri.tryParse(value.trim())?.scheme.toLowerCase();
    return scheme == 'http' || scheme == 'https';
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.shade100,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: Colors.grey.shade400,
          size: placeholderIconSize,
        ),
      ),
    );
  }

  Widget _buildImage() {
    final trimmed = imagePath.trim();
    if (trimmed.isEmpty) {
      return _buildPlaceholder();
    }

    if (isValidHttpsUrl(trimmed)) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: width,
            height: height,
            color: Colors.grey.shade100,
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.grey.shade400,
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                          loadingProgress.expectedTotalBytes!
                    : null,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }

    // Reject cleartext HTTP or unsupported URL schemes.
    if (_isAnyHttpUrl(trimmed)) {
      return _buildPlaceholder();
    }

    final file = File(trimmed);
    if (file.existsSync()) {
      return Image.file(
        file,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  @override
  Widget build(BuildContext context) {
    final image = _buildImage();
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }
    return image;
  }
}
