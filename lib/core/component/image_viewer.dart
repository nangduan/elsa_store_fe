import 'package:flutter/material.dart';

import '../config/app_config.dart';
import '../style/app_text_styles.dart';
import '../text/app_strings.dart';

/// Xem ảnh toàn màn hình: vuốt ngang chuyển ảnh, chụm hai ngón để phóng to.
class ImageViewer extends StatefulWidget {
  const ImageViewer({super.key, required this.paths, this.initial = 0});

  /// Đường dẫn BE (`/uploads/...`) hoặc URL đầy đủ.
  final List<String> paths;
  final int initial;

  static Future<void> show(BuildContext context, List<String> paths, {int initial = 0}) {
    if (paths.isEmpty) return Future.value();
    return showDialog<void>(
      context: context,
      useSafeArea: false,
      builder: (_) => ImageViewer(paths: paths, initial: initial.clamp(0, paths.length - 1)),
    );
  }

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: widget.paths.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) {
              final url = AppConfig.resolveImageUrl(widget.paths[index]);
              return InteractiveViewer(
                maxScale: 4,
                child: Center(
                  child: url == null
                      ? const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48)
                      : Image.network(
                          url,
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
                        ),
                ),
              );
            },
          ),
          SafeArea(
            child: Row(
              children: [
                IconButton(
                  tooltip: AppStrings.close,
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
                const Spacer(),
                if (widget.paths.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Text(
                      '${_index + 1}/${widget.paths.length}',
                      style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
