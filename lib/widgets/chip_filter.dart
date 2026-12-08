// Widget chip filter genre reusable yang reaktif terhadap filterGenre di FilmController.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';

class ChipFilter extends StatelessWidget {
  static const List<String> daftarGenre = [
    'Action',
    'Drama',
    'Comedy',
    'Horror',
    'Sci-Fi',
  ];

  const ChipFilter({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FilmController>();
    final colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 44,
      child: Obx(() {
        final genreAktif = controller.filterGenre.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: daftarGenre.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final genre = daftarGenre[index];
            final terpilih = genreAktif == genre;

            return ChoiceChip(
              label: Text(genre),
              selected: terpilih,
              showCheckmark: false,
              selectedColor: colorScheme.primary,
              backgroundColor: colorScheme.surfaceContainerLow,
              labelStyle: TextStyle(
                color: terpilih ? colorScheme.onPrimary : colorScheme.onSurface,
                fontWeight: terpilih ? FontWeight.w600 : FontWeight.w500,
              ),
              side: BorderSide(
                color: terpilih
                    ? colorScheme.primary
                    : colorScheme.outlineVariant,
              ),
              onSelected: (_) => controller.gantiFilter(genre),
            );
          },
        );
      }),
    );
  }
}
