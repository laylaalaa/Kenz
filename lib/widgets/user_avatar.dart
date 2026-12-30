import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

class AvatarPreset {
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  const AvatarPreset({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });
}

const List<AvatarPreset> kAvatarPresets = [
  AvatarPreset(
    icon: Icons.person,
    backgroundColor: Color(0xffEDE7F6),
    iconColor: Color(0xff4E0189),
  ),
  AvatarPreset(
    icon: Icons.face_retouching_natural,
    backgroundColor: Color(0xffE3F2FD),
    iconColor: Color(0xff1565C0),
  ),
  AvatarPreset(
    icon: Icons.sentiment_very_satisfied,
    backgroundColor: Color(0xffFFF3E0),
    iconColor: Color(0xffEF6C00),
  ),
  AvatarPreset(
    icon: Icons.face_2,
    backgroundColor: Color(0xffFCE4EC),
    iconColor: Color(0xffC2185B),
  ),
  AvatarPreset(
    icon: Icons.face_6,
    backgroundColor: Color(0xffE8F5E9),
    iconColor: Color(0xff2E7D32),
  ),
  AvatarPreset(
    icon: Icons.auto_awesome,
    backgroundColor: Color(0xffE0F7FA),
    iconColor: Color(0xff00838F),
  ),
];

class UserAvatar extends StatelessWidget {
  final double size;
  final String? imagePath;
  final int? avatarIndex;
  final Color borderColor;
  final double borderWidth;

  const UserAvatar({
    super.key,
    this.size = 120,
    this.imagePath,
    this.avatarIndex,
    this.borderColor = Colors.white,
    this.borderWidth = 4,
  });

  Widget _buildAvatarContent(AvatarPreset preset) {
    if (imagePath != null && imagePath!.isNotEmpty) {
      if (kIsWeb ||
          imagePath!.startsWith('http://') ||
          imagePath!.startsWith('https://') ||
          imagePath!.startsWith('blob:')) {
        return Image.network(
          imagePath!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              Icon(preset.icon, size: size * 0.54, color: preset.iconColor),
        );
      } else {
        final file = File(imagePath!);
        if (file.existsSync()) {
          return Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Icon(preset.icon, size: size * 0.54, color: preset.iconColor),
          );
        }
      }
    }
    return Icon(preset.icon, size: size * 0.54, color: preset.iconColor);
  }

  @override
  Widget build(BuildContext context) {
    final preset =
        (avatarIndex != null &&
            avatarIndex! >= 0 &&
            avatarIndex! < kAvatarPresets.length)
        ? kAvatarPresets[avatarIndex!]
        : kAvatarPresets[0];

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: preset.backgroundColor,
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: ClipOval(child: _buildAvatarContent(preset)),
    );
  }
}
