import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'common.dart';
import 'home_page.dart';
import 'over_page.dart';

// один падающий предмет
class Item {
  Item(this.type, this.x);
  final int type; // 0..4
  final double x;
  double y = 0;
}

class GamePage extends StatefulWidget {
  const GamePage({super.key, required this.name});
  final String name;

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  int score = 0;
  int earned = 0; // сколько очков набрано всего (только плюсы)
  int hp = 3;
  int time = 30; // осталось
  int played = 0; // прошло
  int ticks = 0;
  bool paused = false;
  List<int> counts = [0, 0, 0, 0, 0]; // сколько чего поймали
  List<Item> items = [];
  double w = 0, h = 0; // размер экрана
  double px = -1; // позиция персонажа по X
  final random = Random();
  late Timer timer;

  @override
  void initState() {
    super.initState();
    // игровой цикл: 40 раз в секунду
    timer = Timer.periodic(const Duration(milliseconds: 25), (_) => tick());
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  void tick() {
    if (paused || h == 0) return;
    setState(() {
      ticks++;

      // 1) прошла секунда
      if (ticks % 40 == 0) {
        time--;
        played++;
      }

      // 2) новый предмет
      if (ticks % 32 == 0) {
        final x = 30 + random.nextDouble() * (w - 60);
        items.add(Item(random.nextInt(5), x));
      }

      // 3) падение: каждые 100 очков быстрее
      final speed = 4 + (earned ~/ 100) * 1.5;
      for (final item in List.of(items)) {
        item.y += speed;
        final bottom = item.y + 40;

        if (bottom >= h - 90 && (item.x - px).abs() < 50) {
          catchItem(item.type); // поймали
          items.remove(item);
        } else if (bottom >= h - 40) {
          hp--; // упал на землю
          items.remove(item);
        }
      }
    });

    if (hp <= 0 || time <= 0) {
      timer.cancel();
      go(context,
          OverPage(name: widget.name, counts: counts, time: played, score: score));
    }
  }

  void catchItem(int type) {
    counts[type]++;
    score += points[type];

    if (points[type] > 0) {
      final before = earned;
      earned += points[type];
      hp += earned ~/ 50 - before ~/ 50; // каждые 50 очков +1 HP
    }
    if (type == 2) time += 30; // слойка
    if (type == 3) hp--; // рыбья кость
  }

  // диалог Да / Нет
  Future<void> ask(String text, VoidCallback onYes) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false), child: const Text('No')),
          TextButton(
              onPressed: () => Navigator.pop(c, true), child: const Text('Yes')),
        ],
      ),
    );
    if (yes == true) onYes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, box) {
          w = box.maxWidth;
          h = box.maxHeight;
          if (px < 0) px = w / 2;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragUpdate: (d) {
              if (paused) return;
              setState(() => px = (px + d.delta.dx).clamp(40.0, w - 40));
            },
            child: Stack(
              children: [
                // земля
                const Positioned(
                    left: 0, right: 0, bottom: 0, height: 40,
                    child: ColoredBox(color: Colors.brown)),
                // предметы
                for (final item in items)
                  Positioned(
                    left: item.x - 20,
                    top: item.y,
                    child: Text(icons[item.type],
                        style: const TextStyle(fontSize: 30)),
                  ),
                // персонаж
                Positioned(
                  left: px - 40,
                  top: h - 90,
                  child: const Text('🧺👧', style: TextStyle(fontSize: 34)),
                ),
                // счет, HP, время
                Positioned(
                  left: 12,
                  top: 8,
                  child: Text('Score: $score\n❤️ x$hp\nTime : ${fmt(time)}',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Positioned(
                  right: 8,
                  top: 8,
                  child: IconButton(
                    icon: const Icon(Icons.pause, size: 36),
                    onPressed: () => setState(() => paused = true),
                  ),
                ),
                if (paused) pauseMenu(),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget pauseMenu() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Game pause', style: titleStyle.copyWith(color: Colors.white)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => setState(() => paused = false),
              child: const Text('Continue'),
            ),
            ElevatedButton(
              // новая GamePage = всё с нуля
              onPressed: () => ask('Abandon progress and restart the game?',
                  () => go(context, GamePage(name: widget.name))),
              child: const Text('Restart'),
            ),
            ElevatedButton(
              onPressed: () => ask('Abandon progress and quit the game?',
                  () => go(context, const HomePage())),
              child: const Text('Quit'),
            ),
          ],
        ),
      ),
    );
  }
}
