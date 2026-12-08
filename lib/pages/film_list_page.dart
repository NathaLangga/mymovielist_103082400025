// Halaman Daftar Film dengan filter genre, daftar film reaktif, dan alur tambah film via snackbar serta dialog form.

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/chip_filter.dart';
import '../widgets/kartu_film.dart';
import 'film_detail_page.dart';
import 'film_edit_page.dart';

class FilmListPage extends StatelessWidget {
  const FilmListPage({super.key});

  void _tampilkanSnackbarTambah() {
    Get.closeAllSnackbars();
    Get.snackbar(
      'Tambah Film',
      'Mau tambah film?',
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 4),
      mainButton: TextButton(
        onPressed: () {
          Get.closeCurrentSnackbar();
          Get.dialog(const _DialogTambahFilm(), barrierDismissible: false);
        },
        child: const Text('TAMBAH'),
      ),
    );
  }

  void _konfirmasiHapusFilm(Film film) {
    final controller = Get.find<FilmController>();
    Get.dialog(
      AlertDialog(
        title: const Text('Hapus Film'),
        content: Text('Hapus film ${film.judul}?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              controller.hapusFilm(film.id);
              Get.back();
              Get.snackbar(
                'Film Dihapus',
                'Film "${film.judul}" berhasil dihapus.',
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.deepOrange.shade600,
                colorText: Colors.white,
                margin: const EdgeInsets.all(16),
              );
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FilmController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Film')),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 8, bottom: 8),
            child: ChipFilter(),
          ),
          Expanded(
            child: Obx(() {
              final daftarTerfilter = controller.daftarFilmTerfilter;
              final genreAktif = controller.filterGenre.value;

              if (daftarTerfilter.isEmpty) {
                return _EmptyStateDaftarFilm(
                  genreAktif: genreAktif,
                  onResetFilter: genreAktif.isNotEmpty
                      ? () => controller.gantiFilter(genreAktif)
                      : null,
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                itemCount: daftarTerfilter.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final film = daftarTerfilter[index];
                  return KartuFilm(
                    film: film,
                    isListTile: true,
                    onTap: () => Get.to(() => FilmDetailPage(filmId: film.id)),
                    onLongPress: () => Get.to(() => FilmEditPage(film: film)),
                    onDoubleTap: () => _konfirmasiHapusFilm(film),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tampilkanSnackbarTambah,
        tooltip: 'Tambah Film',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _EmptyStateDaftarFilm extends StatelessWidget {
  final String genreAktif;
  final VoidCallback? onResetFilter;

  const _EmptyStateDaftarFilm({
    required this.genreAktif,
    required this.onResetFilter,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sedangFilter = genreAktif.isNotEmpty;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                sedangFilter
                    ? Icons.filter_alt_off_outlined
                    : Icons.movie_outlined,
                size: 42,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              sedangFilter
                  ? 'Tidak Ada Film $genreAktif'
                  : 'Daftar Film Kosong',
              textAlign: TextAlign.center,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sedangFilter
                  ? 'Belum ada film dengan genre $genreAktif. Coba pilih genre lain atau reset filter.'
                  : 'Tekan tombol + di kanan bawah untuk mulai menambahkan film ke katalogmu.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (onResetFilter != null) ...[
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onResetFilter,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Reset Filter'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DialogTambahFilm extends StatefulWidget {
  const _DialogTambahFilm();

  @override
  State<_DialogTambahFilm> createState() => _DialogTambahFilmState();
}

class _DialogTambahFilmState extends State<_DialogTambahFilm> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _catatanController = TextEditingController();

  final RxString _genreTerpilih = ChipFilter.daftarGenre.first.obs;
  final RxDouble _rating = 7.5.obs;
  final Rx<DateTime> _tglTonton = DateTime.now().obs;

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

  void _simpanFilm() {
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
    final filmBaru = Film(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      judul: _judulController.text.trim(),
      genre: _genreTerpilih.value,
      rating: _rating.value,
      tglTonton: _tglTonton.value,
      catatan: _catatanController.text.trim(),
    );

    controller.tambahFilm(filmBaru);
    Get.back();

    Get.snackbar(
      'Film Ditambahkan',
      'Film "${filmBaru.judul}" berhasil ditambahkan.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade600,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return AlertDialog(
      title: const Text('Tambah Film Baru'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _judulController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Judul Film',
                    hintText: 'Contoh: Interstellar',
                  ),
                  validator: (nilai) {
                    final teks = nilai?.trim() ?? '';
                    if (teks.length < 2) {
                      return 'Judul minimal 2 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _catatanController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Catatan',
                    hintText: 'Tulis kesan atau ulasan singkat...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => DropdownButtonFormField<String>(
                    initialValue: _genreTerpilih.value,
                    decoration: const InputDecoration(labelText: 'Genre'),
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
                const SizedBox(height: 14),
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
                const SizedBox(height: 4),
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
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Get.back(), child: const Text('BATAL')),
        FilledButton(onPressed: _simpanFilm, child: const Text('SIMPAN')),
      ],
    );
  }
}
