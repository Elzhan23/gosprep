import 'package:flutter/material.dart';

// Порядок везде один: багет, макарон, слойка, рыбья кость, кость
const icons = ['🥖', '🍪', '🥐', '🐟', '🦴'];
const points = [10, 20, 30, -20, -10];

const titleStyle = TextStyle(fontSize: 32, fontWeight: FontWeight.bold);

// секунды -> 00:30
String fmt(int s) =>
    '${(s ~/ 60).toString().padLeft(2, '0')}:${(s % 60).toString().padLeft(2, '0')}';

// переход на другой экран (старый удаляется)
void go(BuildContext context, Widget page) {
  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
}
