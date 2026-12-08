// Halaman Kamera untuk memotret poster film dengan switch kamera depan/belakang, thumbnail preview, dan penyimpanan ke FilmController.

import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';

class KameraFilmPage extends StatefulWidget {
  final String filmId;

  const KameraFilmPage({super.key, required this.filmId});

  @override
  State<KameraFilmPage> createState() => _KameraFilmPageState();
}

class _KameraFilmPageState extends State<KameraFilmPage>
    with WidgetsBindingObserver {
  final RxBool _sedangMemuat = true.obs;
  final RxBool _siapKamera = false.obs;
  final RxBool _sedangMemotret = false.obs;
  final RxnString _pesanError = RxnString();
  final RxnString _fotoTerakhirPath = RxnString();

  List<CameraDescription> _daftarKamera = [];
  int _indeksKameraAktif = 0;
  CameraController? _cameraController;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _inisialisasiKamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controllerAktif = _cameraController;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      if (controllerAktif != null) {
        _cameraController = null;
        _siapKamera.value = false;
        controllerAktif.dispose();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (_daftarKamera.isNotEmpty && _cameraController == null) {
        _aktifkanKamera(_indeksKameraAktif);
      }
    }
  }

  void _tampilkanError(String pesan) {
    _pesanError.value = pesan;
    _sedangMemuat.value = false;
    _siapKamera.value = false;

    Get.snackbar(
      'Kamera Error',
      pesan,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red.shade600,
      colorText: Colors.white,
      margin: const EdgeInsets.all(16),
    );
  }

  Future<void> _inisialisasiKamera() async {
    _sedangMemuat.value = true;
    _pesanError.value = null;

    try {
      _daftarKamera = await availableCameras();
      if (!mounted) return;

      if (_daftarKamera.isEmpty) {
        _tampilkanError('Kamera tidak ditemukan pada perangkat ini.');
        return;
      }

      final indeksBelakang = _daftarKamera.indexWhere(
        (kamera) => kamera.lensDirection == CameraLensDirection.back,
      );
      _indeksKameraAktif = indeksBelakang != -1 ? indeksBelakang : 0;

      await _aktifkanKamera(_indeksKameraAktif);
    } on CameraException catch (e) {
      if (!mounted) return;
      final pesan = _terjemahkanErrorKamera(e);
      _tampilkanError(pesan);
    } catch (_) {
      if (!mounted) return;
      _tampilkanError('Gagal mengakses kamera. Pastikan izin kamera aktif.');
    }
  }

  String _terjemahkanErrorKamera(CameraException e) {
    final kode = e.code.toLowerCase();
    if (kode.contains('access') || kode.contains('permission')) {
      return 'Izin kamera ditolak. Aktifkan izin kamera di pengaturan perangkat.';
    }
    return e.description ?? 'Terjadi kesalahan saat menginisialisasi kamera.';
  }

  Future<void> _aktifkanKamera(int indeks) async {
    _sedangMemuat.value = true;
    _siapKamera.value = false;
    _pesanError.value = null;

    final controllerLama = _cameraController;
    _cameraController = null;
    if (controllerLama != null) {
      await controllerLama.dispose();
    }

    final controllerBaru = CameraController(
      _daftarKamera[indeks],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    try {
      await controllerBaru.initialize();
      if (!mounted) {
        await controllerBaru.dispose();
        return;
      }
      _cameraController = controllerBaru;
      _siapKamera.value = true;
      _sedangMemuat.value = false;
    } on CameraException catch (e) {
      await controllerBaru.dispose();
      if (!mounted) return;
      _tampilkanError(_terjemahkanErrorKamera(e));
    } catch (_) {
      await controllerBaru.dispose();
      if (!mounted) return;
      _tampilkanError('Tidak dapat membuka kamera yang dipilih.');
    }
  }

  Future<void> _gantiKamera() async {
    if (_sedangMemuat.value || _sedangMemotret.value) return;

    if (_daftarKamera.length < 2) {
      Get.snackbar(
        'Kamera Tunggal',
        'Perangkat ini hanya memiliki satu kamera yang tersedia.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
      return;
    }

    final arahAktif = _daftarKamera[_indeksKameraAktif].lensDirection;
    final arahTarget = arahAktif == CameraLensDirection.back
        ? CameraLensDirection.front
        : CameraLensDirection.back;

    final indeksTarget = _daftarKamera.indexWhere(
      (kamera) => kamera.lensDirection == arahTarget,
    );

    _indeksKameraAktif = indeksTarget != -1
        ? indeksTarget
        : (_indeksKameraAktif + 1) % _daftarKamera.length;

    await _aktifkanKamera(_indeksKameraAktif);
  }

  Future<void> _ambilFoto() async {
    final controller = _cameraController;
    if (controller == null || !_siapKamera.value || _sedangMemotret.value) {
      return;
    }

    _sedangMemotret.value = true;
    try {
      final XFile hasil = await controller.takePicture();
      if (!mounted) return;
      _fotoTerakhirPath.value = hasil.path;
    } on CameraException catch (e) {
      if (!mounted) return;
      Get.snackbar(
        'Gagal Memotret',
        e.description ?? 'Tidak dapat mengambil foto.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } catch (_) {
      if (!mounted) return;
      Get.snackbar(
        'Gagal Memotret',
        'Terjadi kesalahan saat menyimpan foto.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade600,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
      );
    } finally {
      _sedangMemotret.value = false;
    }
  }

  void _tampilkanPreviewFoto(String path) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        final tinggiLayar = MediaQuery.of(sheetContext).size.height;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Preview Poster',
                    style: Theme.of(sheetContext).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: tinggiLayar * 0.58),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.file(
                    File(path),
                    fit: BoxFit.contain,
                    width: double.infinity,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () {
                        Get.find<FilmController>().setPosterPath(
                          widget.filmId,
                          path,
                        );
                        Get.back();
                        Get.back();
                        Get.snackbar(
                          'Poster Diperbarui',
                          'Foto poster film berhasil disimpan.',
                          snackPosition: SnackPosition.BOTTOM,
                          backgroundColor: Colors.teal.shade600,
                          colorText: Colors.white,
                          margin: const EdgeInsets.all(16),
                        );
                      },
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Gunakan Foto Ini'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Kamera Poster'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: Obx(() {
                if (_sedangMemuat.value) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(color: Colors.white),
                        SizedBox(height: 12),
                        Text(
                          'Menyiapkan kamera...',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  );
                }

                final error = _pesanError.value;
                if (error != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.videocam_off_outlined,
                            size: 56,
                            color: Colors.white70,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            error,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: _inisialisasiKamera,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final controller = _cameraController;
                if (!_siapKamera.value || controller == null) {
                  return const SizedBox.shrink();
                }

                return Center(child: CameraPreview(controller));
              }),
            ),
            Positioned(
              top: 16,
              right: 16,
              child: Obx(() {
                final path = _fotoTerakhirPath.value;
                if (path == null) {
                  return const SizedBox.shrink();
                }

                return GestureDetector(
                  onTap: () => _tampilkanPreviewFoto(path),
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Image.file(File(path), fit: BoxFit.cover),
                  ),
                );
              }),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 24,
              child: Obx(() {
                final aktif = _siapKamera.value && !_sedangMemuat.value;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton.filledTonal(
                      onPressed: aktif ? _gantiKamera : null,
                      iconSize: 28,
                      padding: const EdgeInsets.all(14),
                      tooltip: 'Switch Camera',
                      icon: const Icon(Icons.cameraswitch_rounded),
                    ),
                    GestureDetector(
                      onTap: aktif ? _ambilFoto : null,
                      child: Container(
                        width: 72,
                        height: 72,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 4),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: aktif ? Colors.white : Colors.white38,
                          ),
                          child: _sedangMemotret.value
                              ? const Padding(
                                  padding: EdgeInsets.all(18),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 3,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.black87,
                                  size: 28,
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 56),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
