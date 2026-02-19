import 'package:url_launcher/url_launcher.dart';

class ShareHelper {
  /// Share to WhatsApp
  static Future<void> shareToWhatsApp({
    required String title,
    required String url,
  }) async {
    final message = Uri.encodeComponent('$title\n\n$url');
    final whatsappUrl = 'https://wa.me/?text=$message';

    try {
      if (await canLaunchUrl(Uri.parse(whatsappUrl))) {
        await launchUrl(
          Uri.parse(whatsappUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw 'WhatsApp not installed or cannot launch URL';
      }
    } catch (e) {
      throw 'Error launching WhatsApp: $e';
    }
  }

  /// Share to Telegram
  static Future<void> shareToTelegram({
    required String title,
    required String url,
  }) async {
    final message = Uri.encodeComponent('$title\n\n$url');
    final telegramUrl = 'https://t.me/share/url?url=$message';

    try {
      if (await canLaunchUrl(Uri.parse(telegramUrl))) {
        await launchUrl(
          Uri.parse(telegramUrl),
          mode: LaunchMode.externalApplication,
        );
      } else {
        throw 'Telegram not installed or cannot launch URL';
      }
    } catch (e) {
      throw 'Error launching Telegram: $e';
    }
  }

  /// Share using native share sheet
  static Future<void> shareVia({
    required String title,
    required String url,
  }) async {
    final text = '$title\n\n$url';

    try {
      final encodedText = Uri.encodeComponent(text);
      final shareUrl = 'https://share.berita.com/?text=$encodedText';

      if (await canLaunchUrl(Uri.parse(shareUrl))) {
        await launchUrl(
          Uri.parse(shareUrl),
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      throw 'Error sharing: $e';
    }
  }
}
