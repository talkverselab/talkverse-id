import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/tr_text.dart';
import '../services/script_sync.dart';

/// 동네 지도의 장소 하나 — `assets/data/map_places.json`(서버 원고가 있으면 그것). 본보기 = 한국어앱 `features/l0/l0_map.dart`.
/// 장소 id·자리는 모든 언어앱이 같다(uk L0_MAP_GUIDE 12-13). x·y = 코드로 그린 지도 자리, ix·iy = 그림 지도 자리(0~1).
class L0Place {
  final String id, name, emoji;
  final double x, y, ix, iy;
  const L0Place(this.id, this.name, this.emoji, this.x, this.y, this.ix, this.iy);

  static List<L0Place> parse(String raw) => [
        for (final p in ((jsonDecode(raw) as Map<String, dynamic>)['places'] as List).cast<Map<String, dynamic>>())
          L0Place(
            p['id'] as String,
            p['name'] as String,
            p['emoji'] as String? ?? '📍',
            (p['x'] as num).toDouble(),
            (p['y'] as num).toDouble(),
            ((p['ix'] ?? p['x']) as num).toDouble(),
            ((p['iy'] ?? p['y']) as num).toDouble(),
          ),
      ];

  static Future<List<L0Place>>? _f;
  static void clear() => _f = null;
  static Future<List<L0Place>> load() => _f ??= ScriptSync.instance.load('map_places.json').then(parse).catchError((Object _) => const <L0Place>[]);
}

/// L0 상황 지도 — 인도네시아 동네 그림(서버 art/map/id/l0_town.jpg 를 앱에 넣음, 12-13 깃발 지운 판) 위에 장소 핀(ix·iy). 핀을 누르면 [onTap].
/// 그림을 못 읽으면 코드로 그린 동네(_TownPainter).
/// 핀 44pt 이상, 이름표는 한 줄(넘치면 글자를 줄임)이고 이름표 칸은 이웃 핀·이름표와 겹치지 않는 폭까지만(vi 7df0bf1f).
/// 지도는 3:2 가 기본이고, 좁은 화면에서는 위아래 핀(학교·공원)이 겹치지 않을 만큼 높이를 늘린다.
class L0PlaceMap extends StatelessWidget {
  final List<L0Place> places;
  final Map<String, int> done; // 장소별 끝낸 묶음 수
  final Map<String, int> total; // 장소별 묶음 수
  final void Function(L0Place) onTap;
  const L0PlaceMap({super.key, required this.places, required this.done, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        final pin = (w / 11).clamp(44.0, 64.0);
        final font = (pin * 0.24).clamp(10.0, 13.0);
        final labelH = font * 1.3 + 6;
        final itemH = pin + 2 + labelH; // 핀 + 이름표 한 칸의 높이
        // 위아래로 가장 가까운 두 장소(세로 차이가 가장 작은 쌍 중 가로로 핀 하나보다 가까운 것)가 겹치지 않는 높이
        var h = w / 1.5;
        for (final a in places) {
          for (final b in places) {
            final dy = (a.iy - b.iy).abs();
            if (dy > 0.001 && (a.ix - b.ix).abs() * w < pin) h = math.max(h, (itemH + 2) / dy);
          }
        }
        // 맨 아래 장소의 이름표가 지도 안에 들어오게
        final maxY = places.fold<double>(0, (m, p) => math.max(m, p.iy));
        if (maxY < 1) h = math.max(h, (itemH - pin / 2 + 2) / (1 - maxY));

        double cx(L0Place p) => p.ix * w;
        double top(L0Place p) => (p.iy * h - pin / 2).clamp(0.0, math.max(0.0, h - itemH));
        // 이름표 칸 폭: 세로로 겹치는 이웃이 있으면 그 이웃까지 거리 안으로
        double slot(L0Place p) {
          var s = pin * 2.6;
          for (final q in places) {
            if (identical(p, q)) continue;
            final overlapY = top(p) < top(q) + itemH && top(q) < top(p) + itemH;
            if (!overlapY) continue;
            final dx = (cx(p) - cx(q)).abs();
            s = math.min(s, math.min(dx, 2 * (dx - pin / 2)));
          }
          return math.max(s, pin);
        }

        return Container(
          height: h,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
          child: Stack(children: [
            // 그림은 3:2 — 좁은 화면에서 핀이 겹치지 않게 지도를 높이면 그만큼 세로로 늘려 핀 자리(ix·iy)와 맞춘다
            Positioned.fill(child: Image.asset(assetPath('assets/images/map/l0_town.jpg'), fit: BoxFit.fill, errorBuilder: (_, _, _) => const CustomPaint(painter: _TownPainter()))),
            for (final p in places)
              Builder(builder: (_) {
                final s = slot(p);
                return Positioned(
                  left: (cx(p) - s / 2).clamp(0.0, math.max(0.0, w - s)),
                  top: top(p),
                  width: s,
                  height: itemH,
                  child: _Pin(place: p, size: pin, font: font, labelH: labelH, done: done[p.id] ?? 0, total: total[p.id] ?? 0, onTap: () => onTap(p)),
                );
              }),
          ]),
        );
      });
}

/// 동네 바탕 — 잔디, 큰길 두 줄·골목, 아래쪽 바다, 건물 블록, 나무(한국어앱 것과 같은 그림).
class _TownPainter extends CustomPainter {
  const _TownPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEAF4E4));
    final blocks = <(double, double, double, double, int)>[
      (0.04, 0.08, 0.26, 0.30, 0xFFFFF1DC),
      (0.32, 0.06, 0.20, 0.26, 0xFFE3EEFF),
      (0.58, 0.08, 0.20, 0.26, 0xFFFBE4E8),
      (0.80, 0.06, 0.17, 0.28, 0xFFEDE7FB),
      (0.04, 0.50, 0.30, 0.22, 0xFFE6F3F0),
      (0.58, 0.48, 0.22, 0.22, 0xFFFFF1DC),
      (0.82, 0.48, 0.16, 0.24, 0xFFE3EEFF),
    ];
    for (final (x, y, bw, bh, col) in blocks) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * w, y * h, bw * w, bh * h), Radius.circular(w * 0.015)), Paint()..color = Color(col));
    }
    final sea = Path()
      ..moveTo(0, h * 0.93)
      ..cubicTo(w * 0.3, h * 0.88, w * 0.6, h * 1.0, w, h * 0.92)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(sea, Paint()..color = const Color(0xFFBFE0F2));
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = math.min(h, w / 1.5) * 0.07
      ..strokeCap = StrokeCap.round;
    final edge = Paint()
      ..color = const Color(0xFFD8DEE6)
      ..strokeWidth = road.strokeWidth + 2
      ..strokeCap = StrokeCap.round;
    final lines = <(Offset, Offset)>[
      (Offset(0, h * 0.42), Offset(w, h * 0.42)),
      (Offset(0, h * 0.78), Offset(w, h * 0.78)),
      (Offset(w * 0.30, 0), Offset(w * 0.30, h * 0.9)),
      (Offset(w * 0.56, 0), Offset(w * 0.56, h * 0.9)),
      (Offset(w * 0.79, h * 0.42), Offset(w * 0.79, h * 0.78)),
    ];
    for (final (a, b) in lines) {
      canvas.drawLine(a, b, edge);
    }
    for (final (a, b) in lines) {
      canvas.drawLine(a, b, road);
    }
    final dash = Paint()
      ..color = const Color(0xFFF2C14E)
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < w; x += 14) {
      canvas.drawLine(Offset(x, h * 0.42), Offset(math.min(x + 7, w), h * 0.42), dash);
    }
    final tree = Paint()..color = const Color(0xFF9FD3A1);
    final r = w * 0.018;
    for (final (x, y) in const [(0.08, 0.86), (0.14, 0.84), (0.22, 0.87), (0.44, 0.86), (0.50, 0.84), (0.88, 0.84), (0.95, 0.86), (0.40, 0.66), (0.46, 0.70), (0.26, 0.20), (0.53, 0.30)]) {
      canvas.drawCircle(Offset(x * w, y * h), r, tree);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Pin extends StatelessWidget {
  final L0Place place;
  final double size, font, labelH;
  final int done, total;
  final VoidCallback onTap;
  const _Pin({required this.place, required this.size, required this.font, required this.labelH, required this.done, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final all = total > 0 && done >= total;
    return Semantics(
      button: true,
      label: tr(place.name),
      child: GestureDetector(
        key: ValueKey('l0-pin-${place.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Container(
              key: ValueKey('l0-pin-dot-${place.id}'),
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: all ? AppColors.matcha : AppColors.sumi, width: 2),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Text(place.emoji, style: TextStyle(fontSize: size * 0.46)),
            ),
            if (total > 0)
              Positioned(
                right: -8,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: done > 0 ? AppColors.matcha : AppColors.muted, borderRadius: BorderRadius.circular(10), border: Border.all(color: Colors.white, width: 1.5)),
                  child: Text('$done/$total', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
              ),
          ]),
          const SizedBox(height: 2),
          SizedBox(
            height: labelH,
            width: double.infinity,
            child: Center(
              // 칸보다 길면 한 줄을 지키며 글자를 줄인다(잘리거나 이웃 이름표를 덮지 않게)
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Container(
                  key: ValueKey('l0-pin-label-${place.id}'),
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(8)),
                  child: Text(tr(place.name), maxLines: 1, style: TextStyle(fontSize: font, height: 1.2, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
