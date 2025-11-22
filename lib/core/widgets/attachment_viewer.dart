import 'package:flutter/material.dart';
import 'attachment_viewer_platform.dart' if (dart.library.html) 'attachment_viewer_web.dart';

class AttachmentViewer {
  static Future<void> show(BuildContext context, {required String url, required String mimeType}) async {
    await AttachmentPlatform.open(context: context, url: url, mimeType: mimeType);
  }
}