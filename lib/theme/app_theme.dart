import 'package:flutter/material.dart';

/// Askıda görsel kimliği: sıcak, kâğıt-ve-ip estetiği.
class Paper {
  Paper._();

  /// Kâğıt not renkleri (pastel). colorIndex bu listeye indeksler.
  static const List<Color> palette = [
    Color(0xFFFFF7D6), // açık sarı (post-it)
    Color(0xFFDDF3E4), // nane
    Color(0xFFFCE1E4), // pembe
    Color(0xFFE3ECFB), // mavi
    Color(0xFFFFE8CC), // şeftali
    Color(0xFFEDE3FB), // lila
  ];

  static Color paper(int i) => palette[i % palette.length];

  /// Opak panel zemini (saydam değil).
  static const Color bg = Color(0xFFF3E9D6);
  static const Color menuBg = Color(0xFFEADFC6);

  /// Kâğıt üstü yazı rengi.
  static const Color ink = Color(0xFF3B352B);
  static const Color inkFaint = Color(0xFF8A8172);

  /// Çamaşır ipi.
  static const Color rope = Color(0xFF9C7A4E);
  static const Color ropeShadow = Color(0x33000000);

  /// Mandal (clothespin) ahşabı.
  static const Color pegWood = Color(0xFFCB9A5E);
  static const Color pegWoodDark = Color(0xFFA9793F);

  static ThemeData theme() {
    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Segoe UI',
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF9C7A4E),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.transparent,
    );
  }
}
