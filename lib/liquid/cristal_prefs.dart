/*
 * Cristal - ajustes propios. Licencia GPL-3.0.
 */
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CristalPrefs extends ChangeNotifier {
  CristalPrefs._();
  static final CristalPrefs instance = CristalPrefs._();

  SharedPreferences? _store;

  /// Margenes en % para televisores que recortan la imagen.
  int marginX = 3, marginY = 3;
  bool bigClock = true;
  int clockSize = 1; // 0 pequeno, 1 mediano, 2 grande

  static const tintNames = ['neutro', 'azul', 'morado', 'rosa', 'verde', 'naranja'];
  static const _tints = [0, 0xFF0A84FF, 0xFFBF5AF2, 0xFFFF375F, 0xFF30D158, 0xFFFF9F0A];
  int tint = 0, festive = 0; // festive: fiesta elegida en ajustes
  int? preview;
  Rect clockRect = Rect.zero; // donde esta el reloj grande
  Color get tintRaw => Color(_tints[tint]);
  Color? get tintColor => tint == 0 ? null : Color(_tints[tint]).withAlpha(55);
  bool enabled(int i) => _store?.getBool('cristal_fest_on_$i') ?? true;
  int shift(int i, bool end) => _store?.getInt('cristal_fest_${end ? 'e' : 's'}_$i') ?? 0;

  void setTint(int v) {
    tint = v;
    _store?.setInt('cristal_tint', v);
    notifyListeners();
  }

  void select(int i) {
    festive = i;
    if (preview != null) preview = i;
    notifyListeners();
  }

  void showPreview(int? i) {
    preview = i;
    notifyListeners();
  }

  void toggle(int i) {
    _store?.setBool('cristal_fest_on_$i', !enabled(i));
    notifyListeners();
  }

  /// Desplaza inicio o fin entre -15 y +15 dias.
  void move(int i, bool end) {
    final v = shift(i, end);
    _store?.setInt('cristal_fest_${end ? 'e' : 's'}_$i', v >= 15 ? -15 : v + 1);
    notifyListeners();
  }

  Future<void> load() async {
    final store = _store = await SharedPreferences.getInstance();
    marginX = store.getInt('cristal_margin_x') ?? 3;
    marginY = store.getInt('cristal_margin_y') ?? 3;
    bigClock = store.getBool('cristal_big_clock') ?? true;
    clockSize = store.getInt('cristal_clock_size') ?? 1;
    tint = store.getInt('cristal_tint') ?? 0;
    notifyListeners();
  }

  void update({int? x, int? y, bool? clock, int? size}) {
    marginX = x ?? marginX;
    marginY = y ?? marginY;
    bigClock = clock ?? bigClock;
    clockSize = size ?? clockSize;
    _store?.setInt('cristal_margin_x', marginX);
    _store?.setInt('cristal_margin_y', marginY);
    _store?.setBool('cristal_big_clock', bigClock);
    _store?.setInt('cristal_clock_size', clockSize);
    notifyListeners();
  }

  EdgeInsets insets(Size screen) =>
      EdgeInsets.symmetric(horizontal: screen.width * marginX / 100, vertical: screen.height * marginY / 100);
}
