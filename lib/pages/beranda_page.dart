// Halaman Beranda yang menampilkan header gradient, card statistik reaktif bertumpuk, dan 3 film terbaru.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FilmController>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 215 + topPadding,
              child: Stack(
                children: [
                  Container(
                    height: 155 + topPadding,
                    width: double.infinity,
                    padding: EdgeInsets.fromLTRB(20, topPadding + 18, 20, 20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [colorScheme.primary, colorScheme.tertiary],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(28),
                        bottomRight: Radius.circular(28),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.local_movies_rounded,
                              color: colorScheme.onPrimary,
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'MyMovieList',
                              style: textTheme.headlineSmall?.copyWith(
                                color: colorScheme.onPrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Katalog tontonan dan ulasan film pribadimu',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: 108 + topPadding,
                    child: Card(
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 16,
                        ),
                        child: Obx(
                          () => Row(
                            children: [
                              Expanded(
                                child: _ItemStatistik(
                                  ikon: Icons.movie_outlined,
                                  nilai: '${controller.totalFilm}',
                                  label: 'Total Film',
                                ),
                              ),
                              _PembatasVertikal(
                                warna: colorScheme.outlineVariant,
                              ),
                              Expanded(
                                child: _ItemStatistik(
                                  ikon: Icons.star_rounded,
                                  nilai: controller.rataRating.toStringAsFixed(
                                    2,
                                  ),
                                  label: 'Rata Rating',
                                ),
                              ),
                              _PembatasVertikal(
                                warna: colorScheme.outlineVariant,
                              ),
                              Expanded(
                                child: _ItemStatistik(
                                  ikon: Icons.category_outlined,
                                  nilai: controller.genreTerbanyak,
                                  label: 'Genre Top',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Film Terbaru',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Maks. 3 terbaru',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Obx(() {
              final daftarTerbaru = controller.filmTerbaru;
              if (daftarTerbaru.isEmpty) {
                return const _EmptyStateBeranda();
              }

              return SizedBox(
                height: 224,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: daftarTerbaru.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final film = daftarTerbaru[index];
                    return KartuFilm(
                      film: film,
                      onTap: () =>
                          Get.to(() => FilmDetailPage(filmId: film.id)),
                    );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _ItemStatistik extends StatelessWidget {
  final IconData ikon;
  final String nilai;
  final String label;

  const _ItemStatistik({
    required this.ikon,
    required this.nilai,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 20, color: colorScheme.primary),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            nilai,
            maxLines: 1,
            style: textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelSmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _PembatasVertikal extends StatelessWidget {
  final Color warna;

  const _PembatasVertikal({required this.warna});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 44,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: warna,
    );
  }
}

class _EmptyStateBeranda extends StatelessWidget {
  const _EmptyStateBeranda();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.movie_filter_outlined,
                size: 40,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum Ada Film',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Daftar tontonanmu masih kosong. Mulai tambahkan film favoritmu dari tab Daftar Film.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
