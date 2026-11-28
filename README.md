# Mandal 🧷

Masaüstünde **çamaşır ipi** gibi açılan, üstüne **mandalla not asılan** minik bir
yapılacaklar / hatırlatıcı uygulaması. Notlar ipte sallanır; mandallamadan
bırakınca yere düşüp buruşur, çöpe atabilir ya da tekrar ipe asabilirsin.

Tamamen **yerel** çalışır (hesap yok, internet yok, analitik yok), çerçevesiz ve
şeffaftır, her zaman üstte durur ve tek tuşla gizlenir.

> Desktop clothesline sticky-notes app for Windows, built with Flutter. Fully
> local, frameless, always-on-top. UI is in Turkish.

![Mandal ekran görüntüsü](docs/screenshot.png)

## Özellikler

- 🧷 **Çamaşır ipi + mandal:** notlar ipte asılı durur, boş alanı sürükleyince
  sarkaç gibi sallanır.
- 📝 **Üstü çizilebilir maddeler:** bir maddeye tıkla → yapıldı (üstü çizili).
- 🗑️ **Düşür / buruş / çöp:** kartı aşağı sürükle → yere düşüp buruşur; çöpe
  sürükle → silinir; tekrar ipe sürükle → geri asılır.
- 🗂️ **Kategoriler (ipler):** sol menüden kategori **ekle / yeniden adlandır /
  sil**; her kategori kendi ipinde.
- ⌨️ **Tek tuş F8** (yedek: `Ctrl+Alt+A`) → her yerden gizle / göster.
- 🪟 **Çerçevesiz, şeffaf, taşınabilir** kompakt pencere; sistem tepsisi simgesi.
- ↔️ Çok not olunca ip **yatay kaydırılır** (taşma yok).
- 💾 Veri %100 yerel: `%USERPROFILE%\Mandal\mandal.json`.

## Çalıştırma

Gereksinim: [Flutter](https://docs.flutter.dev/get-started/install/windows)
(masaüstü desteği açık), Windows 10/11.

```bash
flutter pub get
flutter run -d windows        # geliştirme
flutter build windows --release   # yayın derlemesi
```

Derlenmiş uygulama: `build\windows\x64\runner\Release\Mandal.exe`

## Veri

Her şey yerelde: `%USERPROFILE%\Mandal\mandal.json` (panonun tamamı — ipler ve
notlar). Uygulama bu dosyayı okur/yazar; başka hiçbir yere veri gitmez.

## Teknoloji

Flutter / Dart · `window_manager` (çerçevesiz/şeffaf/always-on-top) ·
`hotkey_manager` (global kısayol) · `tray_manager` (tepsi) · `uuid`.
Durum yönetimi harici paket olmadan: `ChangeNotifier` + `Ticker`.

## Lisans

MIT — bkz. [LICENSE](LICENSE).
