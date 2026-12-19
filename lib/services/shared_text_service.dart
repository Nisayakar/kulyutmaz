import 'package:receive_sharing_intent/receive_sharing_intent.dart';

/// Paylaşılan öğelerdeki ilk metni veya adresi döndürür.
String? extractSharedText(List<SharedMediaFile> files) {
  final file = files
      .where(
        (file) =>
            file.type == SharedMediaType.text ||
            file.type == SharedMediaType.url,
      )
      .firstOrNull;
  // Paket, paylaşılan metni `path` alanında verir.
  final text = file?.path.trim() ?? '';
  return text.isEmpty ? null : text;
}

class SharedTextService {
  Stream<String> textStream() => ReceiveSharingIntent.instance
      .getMediaStream()
      .map(extractSharedText)
      .where((text) => text != null)
      .cast<String>();

  Future<String?> initialText() async {
    final files = await ReceiveSharingIntent.instance.getInitialMedia();
    final text = extractSharedText(files);
    await ReceiveSharingIntent.instance.reset();
    return text;
  }
}
