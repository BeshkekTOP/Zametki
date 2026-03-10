import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/movie.dart';
import 'movie_form_screen.dart';

class MovieListScreen extends StatelessWidget {
  MovieListScreen({super.key});

  final Box<Movie> _movieBox = Hive.box<Movie>('moviesBox');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Любимые фильмы'),
      ),
      body: ValueListenableBuilder<Box<Movie>>(
        valueListenable: _movieBox.listenable(),
        builder: (context, box, _) {
          if (box.isEmpty) {
            return const Center(
              child: Text('Список фильмов пуст'),
            );
          }

          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final movie = box.getAt(index);
              if (movie == null) return const SizedBox.shrink();

              final key = box.keyAt(index) as int;

              return Dismissible(
                key: ValueKey(key),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  box.deleteAt(index);
                },
                child: ListTile(
                  title: Text(movie.title),
                  subtitle: Text('${movie.year} • ${movie.genre}'),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MovieFormScreen(
                          initialMovie: movie,
                          movieKey: key,
                        ),
                      ),
                    );
                  },
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MovieFormScreen(
                            initialMovie: movie,
                            movieKey: key,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => const MovieFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

