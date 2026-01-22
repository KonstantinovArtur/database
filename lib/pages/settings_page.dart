import 'package:flutter/material.dart';
import '../main.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = MyApp.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListTile(
        title: const Text('Тёмная тема'),
        trailing: Switch(
          value: appState.isDark,
          onChanged: (v) => appState.toggleTheme(v),
        ),
      ),
    );
  }
}
