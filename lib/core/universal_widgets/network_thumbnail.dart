import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../theme/SColor.dart';

/// Loads API thumbnails that may be https URLs or `data:image/...;base64,...`.
/// [Image.network] cannot render data URIs, and full-size covers can fail to
/// decode on device without [cacheWidth]/[cacheHeight].
class NetworkThumbnail extends StatelessWidget {
  const NetworkThumbnail({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.errorIcon = Icons.menu_book_outlined,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData errorIcon;

  static const _networkHeaders = {
    'Accept': 'image/avif,image/webp,image/apng,image/*,*/*;q=0.8',
    'User-Agent':
        'Mozilla/5.0 (Linux; Android 13) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36',
  };

  @override
  Widget build(BuildContext context) {
    final image = _buildImage(context);
    if (borderRadius == null) return image;
    return ClipRRect(borderRadius: borderRadius!, child: image);
  }

  Widget _buildImage(BuildContext context) {
    final normalized = url.trim();
    if (normalized.isEmpty) return _placeholder();

    if (normalized.startsWith('data:image')) {
      final bytes = _decodeDataUri(normalized);
      if (bytes == null || bytes.isEmpty) return _placeholder();
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
        cacheWidth: _decodeWidth(context),
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return Image.network(
      normalized,
      width: width,
      height: height,
      fit: fit,
      gaplessPlayback: true,
      headers: _networkHeaders,
      cacheWidth: _decodeWidth(context),
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      width: width,
      height: height,
      color: SColor.cardAccent,
      alignment: Alignment.center,
      child: Icon(errorIcon, color: SColor.primary, size: 36),
    );
  }

  static Uint8List? _decodeDataUri(String uri) {
    final comma = uri.indexOf(',');
    if (comma < 0 || comma >= uri.length - 1) return null;
    try {
      return base64Decode(
        uri.substring(comma + 1).replaceAll(RegExp(r'\s'), ''),
      );
    } catch (_) {
      return null;
    }
  }

  int? _decodeWidth(BuildContext context) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    if (width != null && width!.isFinite && width! > 0) {
      return (width! * dpr).round().clamp(64, 1080);
    }
    if (height != null && height!.isFinite && height! > 0) {
      return (height! / 0.7 * dpr).round().clamp(64, 1080);
    }
    return null;
  }
}
