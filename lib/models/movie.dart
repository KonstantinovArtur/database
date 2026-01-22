import 'package:hive/hive.dart';

part 'movie.g.dart';

@HiveType(typeId: 0)
class Movie extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  int year;

  @HiveField(2)
  String genre;

  // путь к локальному файлу картинки (или null)
  @HiveField(3)
  String? imagePath;

  Movie({
    required this.title,
    required this.year,
    required this.genre,
    this.imagePath,
  });
}
