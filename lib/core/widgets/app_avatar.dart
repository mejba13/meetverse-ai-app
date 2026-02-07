import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import '../utils/extensions.dart';
import 'pulse_dot.dart';

class AppAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double size;
  final bool showBorder;
  final Color? borderColor;
  final bool isOnline;

  const AppAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.size = 40,
    this.showBorder = false,
    this.borderColor,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: showBorder ? Border.all(color: borderColor ?? AppColors.lime, width: 2) : null,
            gradient: imageUrl == null ? const LinearGradient(
              colors: [AppColors.purple, AppColors.purpleDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ) : null,
          ),
          child: imageUrl != null
              ? ClipOval(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl!,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => _initialsWidget(),
                    errorWidget: (_, _, _) => _initialsWidget(),
                  ),
                )
              : _initialsWidget(),
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.ink, width: 2),
              ),
              child: PulseDot(
                size: size * 0.25,
                color: AppColors.success,
              ),
            ),
          ),
      ],
    );
  }

  Widget _initialsWidget() {
    return Center(
      child: Text(
        name.initials,
        style: AppTypography.labelMedium.copyWith(
          fontSize: size * 0.35,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}
