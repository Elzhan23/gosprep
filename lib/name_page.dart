import 'package:flutter/material.dart';
import 'common.dart';
import 'game_page.dart';

class NamePage extends StatefulWidget {
  const NamePage({super.key});

  @override
  State<NamePage> createState() => _NamePageState();
}

class _NamePageState extends State<NamePage> {
  final formKey = GlobalKey<FormState>();
  final controller = TextEditingController();

  void start() {
    // validate() запускает validator. false = поле пустое
    if (formKey.currentState!.validate()) {
      go(context, GamePage(name: controller.text.trim()));
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: formKey,
            child: Column(
              children: [
                const Text('Player Name', style: titleStyle),
                const Spacer(),
                TextFormField(
                  controller: controller,
                  maxLength: 12,
                  decoration: const InputDecoration(
                      hintText: 'Input your name', border: OutlineInputBorder()),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Введите имя' : null,
                ),
                const Spacer(),
                ElevatedButton(onPressed: start, child: const Text('Start')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
