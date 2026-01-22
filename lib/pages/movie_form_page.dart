import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../models/movie.dart';

class MovieFormPage extends StatefulWidget {
  final Movie? movie; // если передали — редактирование
  const MovieFormPage({super.key, this.movie});

  @override
  State<MovieFormPage> createState() => _MovieFormPageState();
}

class _MovieFormPageState extends State<MovieFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _year;
  late final TextEditingController _genre;

  String? _imagePath;

  bool get isEdit => widget.movie != null;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.movie?.title ?? '');
    _year = TextEditingController(
        text: widget.movie == null ? '' : widget.movie!.year.toString());
    _genre = TextEditingController(text: widget.movie?.genre ?? '');
    _imagePath = widget.movie?.imagePath;
  }

  @override
  void dispose() {
    _title.dispose();
    _year.dispose();
    _genre.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final x = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (x == null) return;

    // Скопируем в документы приложения (чтобы путь был стабильный)
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'movie_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(x.path).copy('${dir.path}/$fileName');

    setState(() => _imagePath = saved.path);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _title.text.trim();
    final year = int.parse(_year.text.trim());
    final genre = _genre.text.trim();

    if (isEdit) {
      final m = widget.movie!;
      m.title = title;
      m.year = year;
      m.genre = genre;
      m.imagePath = _imagePath;
      await m.save();
    } else {
      final box = Hive.box<Movie>('movies');
      await box.add(Movie(title: title, year: year, genre: genre, imagePath: _imagePath));
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Редактировать фильм' : 'Добавить фильм'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Center(
                child: InkWell(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    radius: 44,
                    backgroundImage:
                        _imagePath == null ? null : FileImage(File(_imagePath!)),
                    child: _imagePath == null
                        ? const Icon(Icons.add_a_photo_outlined, size: 28)
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Название'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Введите название' : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _year,
                decoration: const InputDecoration(labelText: 'Год выпуска'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Введите год';
                  final n = int.tryParse(v.trim());
                  if (n == null) return 'Год должен быть числом';
                  if (n < 1888 || n > DateTime.now().year + 1) return 'Странный год 🙂';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _genre,
                decoration: const InputDecoration(labelText: 'Жанр'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Введите жанр' : null,
              ),
              const SizedBox(height: 20),

              FilledButton(
                onPressed: _save,
                child: Text(isEdit ? 'Сохранить' : 'Добавить'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
