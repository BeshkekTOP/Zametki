import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/movie.dart';

class MovieFormScreen extends StatefulWidget {
  const MovieFormScreen({
    super.key,
    this.initialMovie,
    this.movieKey,
  });

  final Movie? initialMovie;
  final int? movieKey;

  @override
  State<MovieFormScreen> createState() => _MovieFormScreenState();
}

class _MovieFormScreenState extends State<MovieFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _yearController;
  late final TextEditingController _genreController;

  late final Box<Movie> _movieBox;

  @override
  void initState() {
    super.initState();
    _movieBox = Hive.box<Movie>('moviesBox');

    _titleController = TextEditingController(
      text: widget.initialMovie?.title ?? '',
    );
    _yearController = TextEditingController(
      text: widget.initialMovie?.year.toString() ?? '',
    );
    _genreController = TextEditingController(
      text: widget.initialMovie?.genre ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _yearController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  Future<void> _saveMovie() async {
    if (!_formKey.currentState!.validate()) return;

    final title = _titleController.text.trim();
    final year = int.parse(_yearController.text.trim());
    final genre = _genreController.text.trim();

    final movie = Movie(title: title, year: year, genre: genre);

    if (widget.movieKey != null) {
      await _movieBox.put(widget.movieKey, movie);
    } else {
      await _movieBox.add(movie);
    }

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialMovie != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Редактировать фильм' : 'Добавить фильм'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Название',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите название фильма';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                decoration: const InputDecoration(
                  labelText: 'Год выпуска',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите год выпуска';
                  }
                  final year = int.tryParse(value.trim());
                  if (year == null || year < 1888 || year > DateTime.now().year + 1) {
                    return 'Введите корректный год';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _genreController,
                decoration: const InputDecoration(
                  labelText: 'Жанр',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Введите жанр';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _saveMovie,
                  icon: const Icon(Icons.save),
                  label: Text(isEditing ? 'Сохранить изменения' : 'Добавить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

