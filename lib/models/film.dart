// Model data Film yang merepresentasikan satu entri film dalam katalog MyMovieList.

class Film {
  final String id;
  final String judul;
  final String genre;
  final double rating;
  final DateTime tglTonton;
  final String catatan;
  final String? posterPath;

  Film({
    required this.id,
    required this.judul,
    required this.genre,
    required this.rating,
    required this.tglTonton,
    required this.catatan,
    this.posterPath,
  });
}
