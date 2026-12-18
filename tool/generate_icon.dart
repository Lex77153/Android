// Рисует иконку, сплэш и логотип программно (без Python и графических редакторов).
// Запуск: dart run tool/generate_icon.dart
import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

final turquoise = img.ColorRgba8(0x00, 0xA3, 0xB4, 255);
final white = img.ColorRgba8(255, 255, 255, 255);
final gold = img.ColorRgba8(0xF2, 0xB7, 0x05, 255);
final clear = img.ColorRgba8(0, 0, 0, 0);

// Метка карты: белая «капля» с золотым восклицательным знаком.
// cx, top — центр и верх метки, height — её полная высота (пиксели).
void drawPin(img.Image im, double cx, double top, double height) {
  // Высота метки = r * (1 + 2.1): круг радиуса r плюс «хвост» до острия.
  final r = height / 3.1;
  final cy = top + r;
  final tipY = cy + 2.1 * r;

  img.fillCircle(
    im,
    x: cx.round(),
    y: cy.round(),
    radius: r.round(),
    color: white,
    antialias: true,
  );
  // Хвост — треугольник от касательных к кругу до острия.
  final a = math.acos(r / (2.1 * r));
  final dx = r * math.sin(a);
  final dy = r * math.cos(a);
  img.fillPolygon(
    im,
    vertices: [
      img.Point(cx.round(), tipY.round()),
      img.Point((cx - dx).round(), (cy + dy).round()),
      img.Point((cx + dx).round(), (cy + dy).round()),
    ],
    color: white,
  );

  // Восклицательный знак: палочка и точка.
  final barW = r * 0.30;
  img.fillRect(
    im,
    x1: (cx - barW / 2).round(),
    y1: (cy - r * 0.58).round(),
    x2: (cx + barW / 2).round(),
    y2: (cy + r * 0.14).round(),
    color: gold,
    radius: barW / 2,
  );
  img.fillCircle(
    im,
    x: cx.round(),
    y: (cy + r * 0.52).round(),
    radius: (r * 0.17).round(),
    color: gold,
    antialias: true,
  );
}

// Рисуем в 2 раза крупнее и уменьшаем: края получаются гладкими.
img.Image render(int size, {required bool background, required double pinH}) {
  final big = size * 2;
  final im = img.Image(width: big, height: big, numChannels: 4);
  img.fill(im, color: background ? turquoise : clear);
  final h = pinH * 2;
  // Центрируем метку по вертикали (острие чуть ниже центра круга).
  drawPin(im, big / 2, (big - h) / 2, h);
  return img.copyResize(
    im,
    width: size,
    height: size,
    interpolation: img.Interpolation.cubic,
  );
}

void save(String name, img.Image im) {
  File('assets/icon/$name').writeAsBytesSync(img.encodePng(im));
  stdout.writeln('assets/icon/$name');
}

void main() {
  Directory('assets/icon').createSync(recursive: true);
  // Иконка целиком (старые Android): фон на всю площадь.
  save('app_icon.png', render(1024, background: true, pinH: 600));
  // Adaptive-иконка: метка внутри безопасной зоны (66% = 676 px).
  save('app_icon_foreground.png', render(1024, background: false, pinH: 520));
  // Сплэш Android 12: холст 1152, метка внутри круга 768.
  save('splash_logo.png', render(1152, background: false, pinH: 560));
  // Логотип для шапки экрана входа.
  save('logo_white.png', render(512, background: false, pinH: 440));
}
