/// `logic.md` Bölüm 9.1'deki demo mesajları; üçü aynı kampanyadır.
const demoA =
    'Sayın Ahmet Yılmaz, PTT kargonuz teslim edilemedi. 24 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: 0532 123 45 67';
const demoB =
    'Sayın Ayşe Demir, PTT kargonuz teslim edilemedi. 12 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: 0505 987 65 43';
const demoC =
    'Sayın Mehmet Kaya, PTT kargonuz teslim edilemedi. 6 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: 0544 111 22 33';

const demoAMasked =
    'Sayın [İSİM], PTT kargonuz teslim edilemedi. 24 saat içinde adresinizi güncelleyin: http://ptt-kargo-takip.xyz/tr Bilgi: [TELEFON]';

const demoSkeleton =
    'sayin [isim] ptt kargonuz teslim edilemedi <sayi> saat icinde adresinizi guncelleyin <link> bilgi [telefon]';

/// Modül 05: gerçek bir kurumdan gelen ama orta risk bulunan ("yanlış alarm") mesaj.
const demoAppeal =
    'İnönü Üniversitesi: Harç ücreti için son gün yarın. Ödenmeyen kayıtlar iptal edilecektir. Ödeme: http://obs.inonu.edu.tr/harc';
