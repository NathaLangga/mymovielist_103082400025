// Unit test untuk memverifikasi fungsi statistik film di lib/utils/statistik.dart.

import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist_103082400025/models/film.dart';
import 'package:mymovielist_103082400025/utils/statistik.dart';

Film _buatFilm({
  required String id,
  required String judul,
  required String genre,
  required double rating,
}) {
  return Film(
    id: id,
    judul: judul,
    genre: genre,
    rating: rating,
    tglTonton: DateTime(2026, 1, 1),
    catatan: 'Catatan $judul',
  );
}

void main() {
  group('Statistik Film', () {
    test('mengembalikan nilai default saat list film kosong', () {
      final List<Film> kosong = [];

      expect(hitungRataRating(kosong), 0.0);
      expect(genreTerbanyak(kosong), 'Belum ada');
      expect(filterFavorit(kosong, 8.0), isEmpty);
    });

    test('menghitung statistik dengan benar untuk satu item', () {
      final daftarFilm = [
        _buatFilm(id: '1', judul: 'Inception', genre: 'Sci-Fi', rating: 9.0),
      ];

      expect(hitungRataRating(daftarFilm), 9.0);
      expect(genreTerbanyak(daftarFilm), 'Sci-Fi');
      expect(filterFavorit(daftarFilm, 8.5).length, 1);
      expect(filterFavorit(daftarFilm, 9.5), isEmpty);
    });

    test('menghitung rata-rata dan genre terbanyak untuk beberapa item', () {
      final daftarFilm = [
        _buatFilm(id: '1', judul: 'Dune', genre: 'Sci-Fi', rating: 8.5),
        _buatFilm(id: '2', judul: 'Interstellar', genre: 'Sci-Fi', rating: 9.5),
        _buatFilm(id: '3', judul: 'Parasite', genre: 'Drama', rating: 9.0),
        _buatFilm(id: '4', judul: 'Mad Max', genre: 'Action', rating: 8.0),
      ];

      expect(hitungRataRating(daftarFilm), 8.75);
      expect(genreTerbanyak(daftarFilm), 'Sci-Fi');
    });

    test('membulatkan rata-rata rating hingga 2 angka di belakang koma', () {
      final daftarFilm = [
        _buatFilm(id: '1', judul: 'Film A', genre: 'Drama', rating: 7.0),
        _buatFilm(id: '2', judul: 'Film B', genre: 'Comedy', rating: 8.0),
        _buatFilm(id: '3', judul: 'Film C', genre: 'Action', rating: 8.0),
      ];

      expect(hitungRataRating(daftarFilm), 7.67);
    });

    test(
      'menyaring film favorit, mengurutkan descending, dan tidak mengubah list asli',
      () {
        final daftarAsli = [
          _buatFilm(id: '1', judul: 'Film A', genre: 'Action', rating: 7.5),
          _buatFilm(id: '2', judul: 'Film B', genre: 'Drama', rating: 8.0),
          _buatFilm(id: '3', judul: 'Film C', genre: 'Sci-Fi', rating: 9.5),
          _buatFilm(id: '4', judul: 'Film D', genre: 'Horror', rating: 8.8),
        ];

        final favorit = filterFavorit(daftarAsli, 8.0);

        expect(favorit.map((f) => f.id).toList(), ['3', '4', '2']);
        expect(daftarAsli.map((f) => f.id).toList(), ['1', '2', '3', '4']);
      },
    );
  });
}
