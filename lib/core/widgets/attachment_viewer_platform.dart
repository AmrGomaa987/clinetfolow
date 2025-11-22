import 'package:flutter/material.dart';

class AttachmentPlatform {
  static Future<void> open({required BuildContext context, required String url, required String mimeType}) async {
    await showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          child: Container(
            padding: const EdgeInsets.all(12),
            constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
            child: Center(
              child: Text('Preview not available. Open externally: $url'),
            ),
          ),
        );
      },
    );
  }
}