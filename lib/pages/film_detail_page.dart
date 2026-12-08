// Halaman Detail Film yang reaktif menampilkan poster, judul, chip genre berwarna, rating bintang, tanggal tonton, dan catatan.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import 'kamera_page.dart';

class FilmDetailPage extends StatelessWidget {
  final String filmId;

  const FilmDetailPage({super.key, required this.filmId});

  static const List<String> _namaBulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  Color _warnaGenre(String genre, ColorScheme colorScheme) {
    switch (genre) {
      case 'Action':
        return Colors.red.shade600;
      case 'Drama':
        return Colors.indigo.shade600;
      case 'Comedy':
        return Colors.amber.shade800;
      case 'Horror':
        return Colors.deepPurple.shade700;
      case 'Sci-Fi':
        return Colors.teal.shade600;
      default:
        return colorScheme.primary;
    }
  }

  String _formatTanggalLengkap(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = _namaBulan[tanggal.month - 1];
    return '$hari $bulan ${tanggal.year}';
  }

  Widget _buildPoster(String? posterPath, ColorScheme colorScheme) {
    if (posterPath != null && posterPath.isNotEmpty) {
      final file = File(posterPath);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholderPoster(colorScheme);
          },
        );
      }
    }
    return _buildPlaceholderPoster(colorScheme);
  }

  Widget _buildPlaceholderPoster(ColorScheme colorScheme) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.movie_creation_outlined,
              size: 56,
              color: colorScheme.onPrimaryContainer,
            ),
            const SizedBox(height: 8),
            Text(
              'Belum ada poster',
              style: TextStyle(
                color: colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBintangRating(double rating) {
    final skorBintang = rating / 2.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        IconData ikon;
        if (skorBintang >= index + 1) {
          ikon = Icons.star_rounded;
        } else if (skorBintang >= index + 0.5) {
          ikon = Icons.star_half_rounded;
        } else {
          ikon = Icons.star_border_rounded;
        }
        return Icon(ikon, color: Colors.amber.shade700, size: 24);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FilmController>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Film')),
      body: Obx(() {
        final film = controller.daftarFilm.firstWhereOrNull(
          (item) => item.id == filmId,
        );

        if (film == null) {
          return const Center(child: Text('Data film tidak ditemukan.'));
        }

        final warnaChip = _warnaGenre(film.genre, colorScheme);

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: _buildPoster(film.posterPath, colorScheme),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                film.judul,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(
                      film.genre,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: warnaChip,
                    side: BorderSide.none,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildBintangRating(film.rating),
                      const SizedBox(width: 6),
                      Text(
                        '${film.rating.toStringAsFixed(1)} / 10',
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Ditonton pada ${_formatTanggalLengkap(film.tglTonton)}',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notes_rounded,
                            size: 20,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Catatan',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        film.catatan.isEmpty
                            ? 'Belum ada catatan untuk film ini.'
                            : film.catatan,
                        style: textTheme.bodyMedium?.copyWith(
                          fontStyle: film.catatan.isEmpty
                              ? FontStyle.italic
                              : FontStyle.normal,
                          color: film.catatan.isEmpty
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Get.to(() => KameraFilmPage(filmId: filmId)),
        tooltip: 'Ambil Poster',
        child: const Icon(Icons.camera_alt_rounded),
      ),
    );
  }
}
