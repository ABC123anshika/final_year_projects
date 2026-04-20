import 'dart:io';
import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final double radius;
  final String? imagePath;
  final VoidCallback? onTap;
  final bool isEditMode;

  const ProfileAvatar({
    super.key,
    this.radius = 50,
    this.imagePath,
    this.onTap,
    this.isEditMode = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget avatarChild;

    if (imagePath != null && imagePath!.isNotEmpty) {
      avatarChild = CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(File(imagePath!)),
      );
    } else {
      avatarChild = CircleAvatar(
        radius: radius,
        child: Icon(Icons.person, size: radius),
      );
    }

    if (!isEditMode) {
      return avatarChild;
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: Alignment.bottomRight,
        children: [
          avatarChild,
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
              shape: BoxShape.circle,
            ),
            padding: EdgeInsets.all(radius * 0.15),
            child: Icon(
              Icons.camera_alt,
              color: Colors.white,
              size: radius * 0.35,
            ),
          ),
        ],
      ),
    );
  }
}
