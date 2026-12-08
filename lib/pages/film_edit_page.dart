// Halaman Edit Film dengan form pre-filled, validasi judul, serta aksi pembaruan ke FilmController.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/chip_filter.dart';

class FilmEditPage extends StatefulWidget {
  final Film film;

  const FilmEditPage({super.key, required this.film});

  @override
  State<FilmEditPage> createState() => _FilmEditPageState();
}

class _FilmEditPageState extends State<FilmEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;
  late final RxString _genreTerpilih;
  late final RxDouble _rating;
  late final Rx<DateTime> _tglTonton;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.film.judul);
    _catatanController = TextEditingController(text: widget.film.catatan);
    final genreAwal = ChipFilter.daftarGenre.contains(widget.film.genre)
        ? widget.film.genre
        : ChipFilter.daftarGenre.first;
    _genreTerpilih = genreAwal.obs;
    _rating = widget.film.rating.clamp(0.0, 10.0).obs;
    _tglTonton = widget.film.tglTonton.obs;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal(BuildContext context) async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tglTonton.value,
      firstDate: DateTime(1950),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (hasil != null) {
      _tglTonton.value = hasil;
    }
  }

  String _formatTanggal(DateTime tanggal) {
    final hari = tanggal.day.toString().padLeft(2, '0');
    final bulan = tanggal.month.toString().padLeft(2, '0');
    return '$hari/$bulan/${tanggal.year}';
  }

  void _perbaruiFilm() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      Get.snackbar(
        'Validasi Gagal',
        'Judul film wajib diisi minimal 2 karakter.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final controller = Get.find<FilmController>();
    final filmDiperbarui = Film(
      id: widget.film.id,
      judul: _judulController.text.trim(),
      genre: _genreTerpilih.value,
      rating: _rating.value,
      tglTonton: _tglTonton.value,
      catatan: _catatanController.text.trim(),
      posterPath: widget.film.posterPath,
    );

    controller.updateFilm(filmDiperbarui);
    Get.back();

    Get.snackbar(
      'Film Diperbarui',
      'Perubahan pada "${filmDiperbarui.judul}" berhasil disimpan.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue.shade600,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _judulController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul Film',
                  prefixIcon: Icon(Icons.movie_outlined),
                ),
                validator: (nilai) {
                  final teks = nilai?.trim() ?? '';
                  if (teks.length < 2) {
                    return 'Judul minimal 2 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _catatanController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Catatan',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.notes_rounded),
                ),
              ),
              const SizedBox(height: 14),
              Obx(
                () => DropdownButtonFormField<String>(
                  initialValue: _genreTerpilih.value,
                  decoration: const InputDecoration(
                    labelText: 'Genre',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: ChipFilter.daftarGenre
                      .map(
                        (genre) => DropdownMenuItem<String>(
                          value: genre,
                          child: Text(genre),
                        ),
                      )
                      .toList(),
                  onChanged: (nilai) {
                    if (nilai != null) {
                      _genreTerpilih.value = nilai;
                    }
                  },
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Rating', style: textTheme.labelLarge),
                        Text(
                          '${_rating.value.toStringAsFixed(1)} / 10.0',
                          style: textTheme.labelLarge?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _rating.value,
                      min: 0.0,
                      max: 10.0,
                      divisions: 20,
                      label: _rating.value.toStringAsFixed(1),
                      onChanged: (nilai) => _rating.value = nilai,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Obx(
                () => InkWell(
                  onTap: () => _pilihTanggal(context),
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Tonton',
                      prefixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(_formatTanggal(_tglTonton.value)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('BATAL'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _perbaruiFilm,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('PERBARUI'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
