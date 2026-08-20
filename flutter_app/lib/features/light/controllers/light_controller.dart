import 'package:flutter/material.dart';

class LightController extends ChangeNotifier {
  LightController({required int colorHex, required int brightness})
    : _selectedColor = Color(colorHex),
      _brightness = brightness.clamp(0, 100).toInt() {
    _hue = HSVColor.fromColor(_selectedColor).hue;
  }

  late double _hue;
  Color _selectedColor;
  int _brightness;

  double get hue => _hue;
  Color get selectedColor => _selectedColor;
  int get brightness => _brightness;

  void setHue(double value) {
    _hue = value % 360;
    _selectedColor = HSVColor.fromAHSV(1, _hue, 1, 1).toColor();
    notifyListeners();
  }

  void setColor(Color color) {
    _selectedColor = color;
    _hue = HSVColor.fromColor(color).hue;
    notifyListeners();
  }

  void setBrightness(int value) {
    _brightness = value.clamp(0, 100).toInt();
    notifyListeners();
  }
}
