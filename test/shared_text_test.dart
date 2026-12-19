import 'package:flutter_test/flutter_test.dart';
import 'package:kulyutmaz/services/shared_text_service.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

SharedMediaFile file(String path, SharedMediaType type) =>
    SharedMediaFile(path: path, type: type);

void main() {
  test('metin ve adres türleri okunur', () {
    expect(
      extractSharedText([file('  metin ', SharedMediaType.text)]),
      'metin',
    );
    expect(
      extractSharedText([file('https://ornek.com', SharedMediaType.url)]),
      'https://ornek.com',
    );
  });

  test('metin yoksa null döner', () {
    expect(extractSharedText([file('/a.png', SharedMediaType.image)]), isNull);
    expect(extractSharedText([]), isNull);
    expect(extractSharedText([file('   ', SharedMediaType.text)]), isNull);
  });
}
