import 'package:kulyutmaz/models/app_role.dart';
import 'package:kulyutmaz/models/kul_answer.dart';
import 'package:kulyutmaz/widgets/kul_mascot.dart';

KulAnswer kulAnswer(
  int id,
  String title,
  List<String> examples, {
  KulCategory category = KulCategory.uygulama,
  KulMood mood = KulMood.calm,
  KulAction? action,
  List<AppRole> roles = const [AppRole.user, AppRole.familyViewer],
  int sortOrder = 100,
  List<String> keywords = const [],
  String? answer,
}) => KulAnswer(
  id: id,
  title: title,
  category: category,
  mood: mood,
  action: action,
  roles: roles,
  sortOrder: sortOrder,
  examples: examples,
  keywords: keywords,
  answer: answer ?? 'Cevap $id metni',
  isActive: true,
);

List<KulAnswer> buildTestKulAnswers() => [
  kulAnswer(
    1,
    'Merhaba',
    ['merhaba', 'selam', 'merhaba kül'],
    category: KulCategory.sohbet,
    mood: KulMood.happy,
    sortOrder: 900,
    answer: '{selam} {ad}! Seni gördüğüme sevindim.',
  ),
  kulAnswer(
    2,
    'Nasılsın?',
    ['nasılsın', 'naber', 'nasıl gidiyor', 'nasılsın kül'],
    category: KulCategory.sohbet,
    mood: KulMood.happy,
    sortOrder: 890,
  ),
  kulAnswer(
    3,
    'Ailemi nasıl eklerim?',
    [
      'ailemi nasıl eklerim',
      'anneme nasıl davet gönderirim',
      'aileme kod göndermek istiyorum',
    ],
    action: KulAction.family,
    mood: KulMood.happy,
    sortOrder: 25,
    keywords: ['aile', 'davet'],
  ),
  kulAnswer(
    4,
    'Bir mesajı nasıl kontrol ederim?',
    ['bir mesajı nasıl kontrol ederim', 'mesaj analiz etmek istiyorum'],
    action: KulAction.analyze,
    mood: KulMood.scan,
    sortOrder: 15,
    keywords: ['analiz'],
  ),
  kulAnswer(
    5,
    'Linke tıkladım, ne yapmalıyım?',
    ['linke tıkladım ne yapmalıyım', 'yanlışlıkla linke girdim'],
    category: KulCategory.dolandiricilik,
    mood: KulMood.alarm,
    sortOrder: 10,
  ),
  kulAnswer(
    6,
    'Bankam benden şifre istedi',
    ['bankam şifre istedi', 'banka beni aradı kod istedi'],
    category: KulCategory.dolandiricilik,
    mood: KulMood.alarm,
    sortOrder: 20,
  ),
  kulAnswer(
    7,
    'Kargo mesajı geldi',
    ['kargo mesajı geldi', 'gümrük ücreti istiyorlar'],
    category: KulCategory.dolandiricilik,
    mood: KulMood.alert,
    sortOrder: 30,
  ),
  kulAnswer(
    8,
    'Şifremi nasıl değiştiririm?',
    ['şifremi nasıl değiştiririm', 'şifre değiştir'],
    action: KulAction.profile,
    sortOrder: 120,
  ),
];

/// Gerçek listeyle aynı büyüklükte (37 satır) veri.
List<KulAnswer> buildFullKulAnswers() => [
  ...buildTestKulAnswers(),
  for (var id = 9; id <= 37; id++)
    kulAnswer(
      id,
      'Soru $id: şifre, ödül ve çekiliş',
      ['örnek soru $id', 'İkinci örnek ğüşıöç $id'],
      category: KulCategory.values[id % KulCategory.values.length],
      mood: KulMood.values[id % KulMood.values.length],
      action: id.isEven ? KulAction.values[id % KulAction.values.length] : null,
      roles: id % 5 == 0
          ? const [AppRole.user]
          : const [AppRole.user, AppRole.familyViewer],
      sortOrder: id,
      keywords: ['anahtar$id'],
    ),
];
