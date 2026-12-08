// Fungsi utilitas untuk menghitung statistik dan menyaring daftar film.

import '../models/film.dart';

double hitungRataRating(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 0.0;
  }

  double totalRating = 0.0;
  for (final film in daftarFilm) {
    totalRating += film.rating;
  }

  final rataRata = totalRating / daftarFilm.length;
  return double.parse(rataRata.toStringAsFixed(2));
}

String genreTerbanyak(List<Film> daftarFilm) {
  if (daftarFilm.isEmpty) {
    return 'Belum ada';
  }

  final Map<String, int> jumlahPerGenre = {};
  for (final film in daftarFilm) {
    jumlahPerGenre[film.genre] = (jumlahPerGenre[film.genre] ?? 0) + 1;
  }

  String genreDominan = jumlahPerGenre.keys.first;
  int jumlahMaksimal = jumlahPerGenre[genreDominan]!;

  for (final entry in jumlahPerGenre.entries) {
    if (entry.value > jumlahMaksimal) {
      genreDominan = entry.key;
      jumlahMaksimal = entry.value;
    }
  }

  return genreDominan;
}

List<Film> filterFavorit(List<Film> daftarFilm, double minRating) {
  final hasilFilter = daftarFilm
      .where((film) => film.rating >= minRating)
      .toList();
  hasilFilter.sort((a, b) => b.rating.compareTo(a.rating));
  return hasilFilter;
}
