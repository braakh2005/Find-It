import 'dart:io';
import 'package:flutter/material.dart';

Widget showReportImage(String? imageUrl) {
  if (imageUrl == null || imageUrl.isEmpty) {
    return const Icon(Icons.image_not_supported);
  }

  final imageFile = File(imageUrl);

  return Image.file(
    imageFile,
    width: 120,
    height: 120,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return const Icon(Icons.broken_image);
    },
  );
}