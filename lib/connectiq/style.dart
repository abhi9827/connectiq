import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'topics.dart';

const ink = Color(0xff152e32);
const teal = Color(0xff116958);
const muted = Color(0xff546966);
const line = Color(0xffdce5e0);
const mint = Color(0xffe0f2e9);
const paper = Color(0xfff6f8f5);
const coral = Color(0xffff895f);

ThemeData connectTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: teal,
    primary: teal,
    surface: Colors.white,
    onSurface: ink,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  return base.copyWith(
    scaffoldBackgroundColor: paper,
    textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: shape,
        minimumSize: const Size(0, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: shape,
        minimumSize: const Size(0, 48),
        side: const BorderSide(color: Color(0xffa7beb7)),
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    dialogTheme: const DialogThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: const ChipThemeData(
      side: BorderSide(color: line),
      selectedColor: mint,
      checkmarkColor: teal,
    ),
    dividerColor: line,
  );
}

const heading = TextStyle(
  fontSize: 21,
  fontWeight: FontWeight.w700,
  letterSpacing: -.5,
);
const body = TextStyle(fontSize: 15, height: 1.52, color: muted);
const kicker = TextStyle(
  fontSize: 11,
  letterSpacing: 1.6,
  fontWeight: FontWeight.w800,
  color: teal,
);

extension GroupStyle on Group {
  (IconData, Color) get style => switch (this) {
    Group.outdoors => (Icons.landscape_outlined, teal),
    Group.music => (Icons.headphones_rounded, Color(0xff7952ac)),
    Group.food => (Icons.local_cafe_outlined, Color(0xffbc572e)),
    Group.arts => (Icons.palette_outlined, Color(0xff346fa2)),
    Group.sports => (Icons.directions_run_rounded, Color(0xffb48116)),
    Group.tech => (Icons.code_rounded, Color(0xff4250ab)),
    Group.hobbies => (Icons.extension_outlined, Color(0xffac4c75)),
  };
}

class Panel extends StatelessWidget {
  const Panel(
    this.child, {
    super.key,
    this.color = Colors.white,
    this.padding = 22,
  });
  final Widget child;
  final Color color;
  final double padding;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(22),
    ),
    child: Padding(padding: EdgeInsets.all(padding), child: child),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: 41,
        height: 32,
        child: Stack(
          children: [
            for (final (i, color) in [teal, coral].indexed)
              Positioned(
                left: i * 13,
                top: i == 0 ? 5 : 0,
                width: 26,
                height: 26,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(width: 5, color: color),
                  ),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(width: 7),
      const Text(
        'ConnectIQ',
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 23,
          letterSpacing: -1.1,
        ),
      ),
    ],
  );
}

// A small vector landscape scales with the cover, including narrow phones.
class Landscape extends CustomPainter {
  const Landscape();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 540, size.height / 280);
    final brush = Paint();
    void shape(int color, List<double> points) {
      final path = Path()..moveTo(points.first, points[1]);
      for (var i = 2; i < points.length; i += 2) {
        path.lineTo(points[i], points[i + 1]);
      }
      canvas.drawPath(path..close(), brush..color = Color(color));
    }

    for (final r in [89.0, 72.0, 56.0]) {
      canvas.drawCircle(
        const Offset(340, 104),
        r,
        brush..color = r == 56 ? coral : const Color(0x24ff9267),
      );
    }
    for (final (x, y) in [(159.0, 84.0), (186.0, 65.0), (221.0, 77.0)]) {
      canvas.drawPath(
        Path()
          ..moveTo(x - 10, y - 3)
          ..quadraticBezierTo(x - 4, y - 4, x, y + 2)
          ..quadraticBezierTo(x + 3, y - 4, x + 10, y - 6)
          ..quadraticBezierTo(x + 3, y - 2, x, y + 6)
          ..quadraticBezierTo(x - 4, y, x - 10, y - 3),
        brush..color = ink,
      );
    }
    shape(0xffa2cec0, [
      0,
      260,
      82,
      179,
      125,
      155,
      155,
      167,
      228,
      98,
      255,
      126,
      270,
      121,
      329,
      166,
      410,
      109,
      480,
      148,
      540,
      80,
      540,
      280,
      0,
      280,
    ]);
    shape(0xff549e8e, [
      0,
      280,
      130,
      200,
      216,
      158,
      240,
      167,
      290,
      128,
      310,
      144,
      334,
      131,
      426,
      51,
      540,
      136,
      540,
      280,
    ]);
    shape(0xff2c7b70, [
      426,
      51,
      404,
      121,
      422,
      118,
      359,
      203,
      540,
      246,
      540,
      136,
    ]);
    shape(0xfffff9e8, [
      364,
      105,
      426,
      51,
      489,
      98,
      448,
      84,
      451,
      98,
      418,
      79,
      399,
      100,
      400,
      89,
    ]);
    shape(0xfff9faf0, [
      190,
      134,
      228,
      98,
      255,
      126,
      227,
      116,
      220,
      126,
      217,
      119,
    ]);
    shape(0xff247565, [
      0,
      280,
      79,
      239,
      168,
      191,
      228,
      185,
      297,
      198,
      387,
      166,
      456,
      148,
      540,
      159,
      540,
      280,
    ]);
    shape(0xff164f4c, [
      0,
      280,
      105,
      258,
      199,
      217,
      288,
      223,
      370,
      198,
      447,
      186,
      540,
      120,
      540,
      280,
    ]);
    shape(0xff0e393b, [
      112,
      280,
      234,
      248,
      328,
      252,
      410,
      232,
      540,
      198,
      540,
      280,
    ]);
    final rng = math.Random(7);
    for (final (x, y, h, n, color) in [
      (122, 257, 41, 9, 0xff164f4c),
      (395, 245, 92, 13, 0xff0e393b),
    ]) {
      for (var i = 0; i < n; i++) {
        final a = x + 13.0 * i,
            b = y - i * 3.7,
            height = h * (.35 + rng.nextDouble() * .8);
        for (var j = 0; j < 4; j++) {
          final top = b - height + height * j * .19,
              w = height * (.09 + j * .027);
          shape(color, [
            a,
            top,
            a - w,
            top + height * .46,
            a + w,
            top + height * .46,
          ]);
        }
      }
    }
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 160, 280),
      Paint()
        ..shader = const LinearGradient(colors: [mint, Color(0x00e0f2e9)])
            .createShader(const Rect.fromLTWH(0, 0, 160, 280)),
    );
  }

  @override
  bool shouldRepaint(Landscape oldDelegate) => false;
}
