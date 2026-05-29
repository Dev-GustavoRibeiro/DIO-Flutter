import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/utils/image_helper.dart';

class ContactAvatarPicker extends StatelessWidget {
  final String? imagePath;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const ContactAvatarPicker({
    Key? key,
    this.imagePath,
    required this.onTap,
    this.onClear,
  }) : super(key: key);

  @override
  Widget build(key) {
    final theme = Theme.of(key);
    final hasImage = ImageHelper.imageExists(imagePath);

    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: theme.colorScheme.primary,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 60,
              backgroundColor: theme.colorScheme.primary.withOpacity(0.05),
              backgroundImage: hasImage ? FileImage(File(imagePath!)) : null,
              child: !hasImage
                  ? Icon(
                      Icons.person_add_alt_1_rounded,
                      size: 48,
                      color: theme.colorScheme.primary,
                    )
                  : null,
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: InkWell(
              onTap: onTap,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ),
          if (hasImage && onClear != null)
            Positioned(
              top: 0,
              right: 0,
              child: InkWell(
                onTap: onClear,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.redAccent,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close_rounded,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
