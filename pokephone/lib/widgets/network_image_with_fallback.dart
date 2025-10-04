import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// A small helper widget that tries to load a network image, and on failure
/// will retry using https (if the original URL was http) and finally show
/// a built-in placeholder icon when loading fails.
class NetworkImageWithFallback extends StatefulWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;

  const NetworkImageWithFallback({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit,
  });

  @override
  State<NetworkImageWithFallback> createState() => _NetworkImageWithFallbackState();
}

class _NetworkImageWithFallbackState extends State<NetworkImageWithFallback> {
  late String _currentUrl;
  bool _triedHttps = false;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.imageUrl;
  }

  @override
  Widget build(BuildContext context) {
    // Use CachedNetworkImage to get disk + memory caching.
    if (_currentUrl.isEmpty) {
      return Container(
        width: widget.width,
        height: widget.height,
        color: Colors.white.withAlpha(5),
        child: Center(
          child: Icon(
            Icons.image_not_supported,
            size: (widget.width ?? widget.height ?? 48) / 2,
            color: Colors.grey.shade600,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: _currentUrl,
      width: widget.width,
      height: widget.height,
      fit: widget.fit,
      // small circular progress indicator while loading
      progressIndicatorBuilder: (context, url, progress) {
        return SizedBox(
          width: widget.width,
          height: widget.height,
          child: const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        );
      },
      // On error, try https once, otherwise show fallback icon
      errorWidget: (context, url, error) {
        if (!_triedHttps && _currentUrl.startsWith('http://')) {
          _triedHttps = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            setState(() {
              _currentUrl = _currentUrl.replaceFirst('http://', 'https://');
            });
          });

          return SizedBox(
            width: widget.width,
            height: widget.height,
            child: const Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          );
        }

        return Container(
          width: widget.width,
          height: widget.height,
          color: Colors.white.withAlpha(5),
          child: Center(
            child: Icon(
              Icons.image_not_supported,
              size: (widget.width ?? widget.height ?? 48) / 2,
              color: Colors.grey.shade600,
            ),
          ),
        );
      },
    );
  }
}
