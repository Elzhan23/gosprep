import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'common.dart';
import 'name_page.dart';

class RankingPage extends StatefulWidget {
  const RankingPage(
      {super.key, required this.name, required this.time, required this.score});
  final String name;
  final int time;
  final int score;

  @override
  State<RankingPage> createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> {
  List<dynamic> rows = [];

  @override
  void initState() {
    super.initState();
    saveAndLoad();
  }

  Future<void> saveAndLoad() async {
    final prefs = await SharedPreferences.getInstance();
    // 1) читаем старые результаты
    final list = jsonDecode(prefs.getString('ranks') ?? '[]') as List;
    // 2) добавляем новый
    list.add({'name': widget.name, 'time': widget.time, 'score': widget.score});
    // 3) сортируем: больший счет выше
    list.sort((a, b) => (b['score'] as int).compareTo(a['score'] as int));
    // 4) сохраняем
    await prefs.setString('ranks', jsonEncode(list));
    if (mounted) setState(() => rows = list);
  }

  TableRow row(List<String> cells) {
    return TableRow(children: [
      for (final c in cells)
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(c, textAlign: TextAlign.center),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 24),
            const Text('Rankings', style: titleStyle),
            Expanded(
              child: SingleChildScrollView(
                child: Table(
                  children: [
                    row(['Rank', 'Name', 'Time', 'Score']),
                    for (int i = 0; i < rows.length; i++)
                      row([
                        '${i + 1}',
                        rows[i]['name'],
                        fmt(rows[i]['time']),
                        '${rows[i]['score']}',
                      ]),
                  ],
                ),
              ),
            ),
            TextButton(
              onPressed: () => go(context, const NamePage()),
              child: const Text('- Tap To Retry -', style: TextStyle(fontSize: 22)),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
