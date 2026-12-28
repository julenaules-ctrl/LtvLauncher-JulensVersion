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

  Future<void> load() async {
    final store = _store = await SharedPreferences.getInstance();
    marginX = store.getInt('cristal_margin_x') ?? 3;
    marginY = store.getInt('cristal_margin_y') ?? 3;
    bigClock = store.getBool('cristal_big_clock') ?? true;
    clockSize = store.getInt('cristal_clock_size') ?? 1;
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
