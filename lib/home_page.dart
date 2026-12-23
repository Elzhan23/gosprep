import 'package:flutter/material.dart';
import 'common.dart';
import 'name_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 40),
              const Text('French dessert\ncollector',
                  textAlign: TextAlign.center, style: titleStyle),
              const Spacer(),
              TextButton(
                onPressed: () => go(context, const NamePage()),
                child: const Text('- Game Start -', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
