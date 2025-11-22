import 'package:flutter/material.dart';
import 'dart:html' as html;

class AttachmentPlatform {
  static Future<void> open({required BuildContext context, required String url, required String mimeType}) async {
    if (mimeType.toLowerCase().contains('pdf')) {
      html.window.open(url, '_blank');
      return;
    }
    await showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: Container(
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
            child: InteractiveViewer(
              child: Image.network(url, fit: BoxFit.contain),
            ),
          ),
        );
      },
    );
  }
}