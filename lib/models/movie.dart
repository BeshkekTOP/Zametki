import 'package:hive/hive.dart';

class Movie {
  final String title;
  final int year;
  final String genre;

  Movie({
    required this.title,
    required this.year,
    required this.genre,
  });
}

class MovieAdapter extends TypeAdapter<Movie> {
  @override
  final int typeId = 0;

  @override
  Movie read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };

    return Movie(
      title: fields[0] as String,
      year: fields[1] as int,
      genre: fields[2] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Movie obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.title)
      ..writeByte(1)
      ..write(obj.year)
      ..writeByte(2)
      ..write(obj.genre);
  }
}
