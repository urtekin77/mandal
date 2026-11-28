import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hotkey_manager/hotkey_manager.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'ui/clothesline_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await windowManager.ensureInitialized();
  await hotKeyManager.unregisterAll();

  // KOMPAKT, TAMAMEN ŞEFFAF panel; ekranın ÜST-ORTASINDA durur.
  // SABİT MANTIKSAL boyut (DPI/çözünürlükten bağımsız). 5-6 kart sığar;
  // 1200 genişlik ölçekli dizüstünde de (mantıksal ~1280) ekranı kaplamaz.
  const winW = 1200.0;
  const winH = 300.0;

  final options = WindowOptions(
    size: Size(winW, winH),
    center: false,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    alwaysOnTop: true,
    windowButtonVisibility: false,
  );

  final state = await AppState.create();

  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setAsFrameless();
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setHasShadow(false);
    await windowManager.show();
    await windowManager.focus();
    // Pencere gerçekleştikten SONRA (kısa gecikme = güvenilir boyut) imlecin
    // bulunduğu ekranın üst-ortasına yerleş.
    await Future.delayed(const Duration(milliseconds: 150));
    await windowManager.setAlignment(Alignment.topCenter);
  });

  runApp(MandalApp(state: state));
}

class MandalApp extends StatefulWidget {
  const MandalApp({super.key, required this.state});
  final AppState state;

  @override
  State<MandalApp> createState() => _MandalAppState();
}

class _MandalAppState extends State<MandalApp>
    with TrayListener, WindowListener {
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    windowManager.addListener(this);
    _initTray();
    _registerHotkey();
  }

  @override
  void dispose() {
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    hotKeyManager.unregisterAll();
    widget.state.flush();
    super.dispose();
  }

  Future<void> _initTray() async {
    await trayManager.setIcon('assets/tray_icon.ico');
    await trayManager.setToolTip('Mandal – notların ipte');
    await trayManager.setContextMenu(Menu(items: [
      MenuItem(key: 'toggle', label: 'Göster / Gizle'),
      MenuItem.separator(),
      MenuItem(key: 'quit', label: 'Çıkış'),
    ]));
  }

  Future<void> _registerHotkey() async {
    // TEK TUŞ: F8 (her yerden aç/gizle).
    // Not: modifiers boş liste [] olmalı — null gönderilirse Windows eklentisi
    // (hotkey_manager_windows 0.2.0) native tarafta çöküyor.
    await hotKeyManager.register(
      HotKey(
        key: PhysicalKeyboardKey.f8,
        modifiers: const [],
        scope: HotKeyScope.system,
      ),
      keyDownHandler: (_) => _toggle(),
    );
    // Yedek kombinasyon: Ctrl + Alt + A.
    await hotKeyManager.register(
      HotKey(
        key: PhysicalKeyboardKey.keyA,
        modifiers: [HotKeyModifier.control, HotKeyModifier.alt],
        scope: HotKeyScope.system,
      ),
      keyDownHandler: (_) => _toggle(),
    );
  }

  Future<void> _show() async {
    await windowManager.show();
    await windowManager.focus();
    // Her açılışta imlecin bulunduğu ekranın üst-ortasına yerleş.
    await Future.delayed(const Duration(milliseconds: 120));
    await windowManager.setAlignment(Alignment.topCenter);
    setState(() => _visible = true);
  }

  Future<void> _hide() async {
    widget.state.flush();
    await windowManager.hide();
    setState(() => _visible = false);
  }

  Future<void> _toggle() async {
    if (_visible) {
      await _hide();
    } else {
      await _show();
    }
  }

  // --- Tray olayları ---
  @override
  void onTrayIconMouseDown() => _toggle();

  @override
  void onTrayIconRightMouseDown() => trayManager.popUpContextMenu();

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'toggle':
        _toggle();
        break;
      case 'quit':
        widget.state.flush();
        windowManager.destroy();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mandal',
      theme: Paper.theme(),
      home: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.escape): _hide,
        },
        child: Focus(
          autofocus: true,
          child: ClotheslinePage(
            state: widget.state,
            onHide: _hide,
          ),
        ),
      ),
    );
  }
}
