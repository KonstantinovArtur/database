import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/movie.dart';
import 'movie_form_page.dart';
import 'settings_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final box = Hive.box<Movie>('movies');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Любимые фильмы'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MovieFormPage()),
        ),
        child: const Icon(Icons.add),
      ),
      body: ValueListenableBuilder(
        valueListenable: box.listenable(),
        builder: (context, Box<Movie> b, _) {
          if (b.values.isEmpty) {
            return const Center(child: Text('Список пуст. Добавь фильм 👇'));
          }

          final movies = b.values.toList();

          return ListView.separated(
            itemCount: movies.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final m = movies[i];

              return ListTile(
                leading: m.imagePath == null
                    ? const CircleAvatar(child: Icon(Icons.movie))
                    : CircleAvatar(
                        backgroundImage: FileImage(File(m.imagePath!)),
                      ),
                title: Text(m.title),
                subtitle: Text('${m.year} • ${m.genre}'),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MovieFormPage(movie: m),
                  ),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async => m.delete(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
