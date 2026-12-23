import 'package:flutter/material.dart';
import 'common.dart';
import 'ranking_page.dart';

class OverPage extends StatelessWidget {
  const OverPage(
      {super.key,
      required this.name,
      required this.counts,
      required this.time,
      required this.score});
  final String name;
  final List<int> counts;
  final int time;
  final int score;

  Widget line(String left, String right) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(left, style: const TextStyle(fontSize: 24)),
          Text(right, style: const TextStyle(fontSize: 24)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const Text('Game over', style: titleStyle),
              const SizedBox(height: 16),
              // картинка, количество, очки за этот тип
              for (int i = 0; i < 5; i++)
                line('${icons[i]}  x${counts[i]}', '${counts[i] * points[i]}'),
              line('TIME', fmt(time)),
              line('SCORE', '$score'),
              const Spacer(),
              ElevatedButton(
                onPressed: () => go(context,
                    RankingPage(name: name, time: time, score: score)),
                child: const Text('Next →'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
