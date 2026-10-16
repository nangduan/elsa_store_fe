import 'package:flutter/material.dart';

import '../color/app_colors.dart';
import '../color/status_colors.dart';
import '../config/app_config.dart';
import '../style/app_dimens.dart';
import '../style/app_text_styles.dart';
import '../utils/formatters.dart';

/// Biểu tượng nhỏ kèm một dòng chữ.
class IconText extends StatelessWidget {
  const IconText({
    super.key,
    required this.icon,
    required this.text,
    this.iconColor,
    this.iconSize = 16,
    this.style,
    this.maxLines = 1,
  });

  final IconData icon;
  final String text;
  final Color? iconColor;
  final double iconSize;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: iconSize, color: iconColor ?? AppColors.inkTertiary),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            text,
            style: style ?? AppTextStyles.bodySmall,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Khối thông báo ngắn có màu theo sắc thái (lưu ý, đã chuyển nhân viên…).
class NoticeBanner extends StatelessWidget {
  const NoticeBanner({
    super.key,
    required this.text,
    this.icon = Icons.info_outline_rounded,
    this.tone = StatusTone.info,
  });

  final String text;
  final IconData icon;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final colors = tone.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(color: colors.background, borderRadius: AppRadius.smAll),
      child: IconText(
        icon: icon,
        iconColor: colors.foreground,
        text: text,
        maxLines: 4,
        style: AppTextStyles.bodySmall.colored(colors.foreground),
      ),
    );
  }
}

/// Ảnh tròn chữ cái đầu của một người (khách, nhân viên).
class AppAvatar extends StatelessWidget {
  const AppAvatar({super.key, required this.name, this.size = 40, this.tone = StatusTone.brand, this.imageUrl});

  final String name;
  final double size;
  final StatusTone tone;

  /// Ảnh đại diện (đường dẫn BE hoặc URL đầy đủ); không có / lỗi thì hiện chữ cái đầu của [name].
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = tone.colors;
    final initials = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: colors.background, shape: BoxShape.circle),
      child: Text(
        Fmt.initials(name),
        style: AppTextStyles.bodyStrong.copyWith(color: colors.foreground, fontSize: size * 0.38),
      ),
    );
    final url = AppConfig.resolveImageUrl(imageUrl);
    if (url == null) return initials;
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => initials,
        loadingBuilder: (_, child, progress) => progress == null ? child : initials,
      ),
    );
  }
}

/// Ảnh vuông từ đường dẫn BE (`/uploads/...`) hoặc URL đầy đủ; thiếu ảnh hoặc lỗi thì hiện biểu tượng thay thế.
class NetworkThumb extends StatelessWidget {
  const NetworkThumb({
    super.key,
    required this.path,
    this.size = 56,
    this.icon = Icons.image_outlined,
    this.radius = AppRadius.smAll,
  });

  final String? path;
  final double size;
  final IconData icon;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) {
    final url = AppConfig.resolveImageUrl(path);
    final placeholder = Container(
      width: size,
      height: size,
      color: AppColors.surfaceSunk,
      child: Icon(icon, size: size * 0.42, color: AppColors.inkTertiary),
    );
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox(
        width: size,
        height: size,
        child: url == null
            ? placeholder
            : Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => placeholder,
                loadingBuilder: (_, child, progress) => progress == null ? child : placeholder,
              ),
      ),
    );
  }
}
