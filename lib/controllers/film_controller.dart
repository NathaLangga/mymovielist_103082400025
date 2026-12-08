// Controller GetX untuk mengelola state daftar film, filter genre, statistik, dan navigasi tab.

import 'package:get/get.dart';

import '../models/film.dart';
import '../utils/statistik.dart' as statistik;

class FilmController extends GetxController {
  var daftarFilm = <Film>[].obs;
  var filterGenre = ''.obs;
  var tabIndex = 0.obs;

  void gantiTab(int index) {
    tabIndex.value = index;
  }

  void tambahFilm(Film film) {
    daftarFilm.add(film);
  }

  void updateFilm(Film filmBaru) {
    final index = daftarFilm.indexWhere((film) => film.id == filmBaru.id);
    if (index != -1) {
      daftarFilm[index] = filmBaru;
    }
  }

  void hapusFilm(String id) {
    daftarFilm.removeWhere((film) => film.id == id);
  }

  void setPosterPath(String id, String path) {
    final index = daftarFilm.indexWhere((film) => film.id == id);
    if (index != -1) {
      final lama = daftarFilm[index];
      daftarFilm[index] = Film(
        id: lama.id,
        judul: lama.judul,
        genre: lama.genre,
        rating: lama.rating,
        tglTonton: lama.tglTonton,
        catatan: lama.catatan,
        posterPath: path,
      );
    }
  }

  void gantiFilter(String genre) {
    if (filterGenre.value == genre) {
      filterGenre.value = '';
    } else {
      filterGenre.value = genre;
    }
  }

  List<Film> get daftarFilmTerfilter {
    final genreAktif = filterGenre.value;
    final semuaFilm = daftarFilm.toList();
    if (genreAktif.isEmpty) {
      return semuaFilm;
    }
    return semuaFilm.where((film) => film.genre == genreAktif).toList();
  }

  List<Film> get filmTerbaru {
    final terurut = daftarFilm.toList()
      ..sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
    return terurut.take(3).toList();
  }

  int get totalFilm => daftarFilm.length;

  double get rataRating => statistik.hitungRataRating(daftarFilm.toList());

  String get genreTerbanyak => statistik.genreTerbanyak(daftarFilm.toList());
}
