import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/history_store.dart';
import 'manual_input_screen.dart';
import 'processing_screen.dart';
import 'result_screen.dart';

/// Layar Kamera (FR-01): ambil foto dari kamera / galeri / ketik manual.
///
/// Framing guide + tombol shutter + opsi galeri & ketik manual.
/// [onCaptured] dipanggil dengan path file foto (null = user batal).
class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key, this.onCaptured, this.onManualInput});

  /// Dipanggil setelah user jepret / pilih dari galeri. Path null = batal.
  final void Function(String? imagePath)? onCaptured;

  /// Dipanggil saat user memilih "ketik manual".
  final VoidCallback? onManualInput;

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  bool _flashOn = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF171A17),
      body: SafeArea(
        child: Column(
          children: [
            // header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Pindai Komposisi',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF232823),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: const Color(0xFF333A33)),
                    ),
                    child: const Text(
                      '⚡ On-device',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFC9CFC6),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // viewfinder + framing guide
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFF20241F),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Stack(
                  children: [
                    // tip bar
                    Positioned(
                      top: 14,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.35),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Posisikan daftar komposisi di dalam bingkai',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFFE8EAE4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // dashed frame
                    Center(
                      child: Container(
                        width: 220,
                        height: 260,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.85),
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // shutter row
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MiniButton(
                    icon: Icons.photo_library_outlined,
                    label: 'galeri',
                    onTap: () => _pickFromGallery(context),
                  ),
                  GestureDetector(
                    onTap: () => _takePhoto(context),
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF0C6B44),
                        ),
                      ),
                    ),
                  ),
                  _MiniButton(
                    icon: Icons.keyboard_outlined,
                    label: 'ketik manual',
                    onTap: () => _manualInput(context),
                  ),
                ],
              ),
            ),

            // flash toggle
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => setState(() => _flashOn = !_flashOn),
                    icon: Icon(
                      _flashOn ? Icons.flash_on : Icons.flash_off,
                      color: _flashOn ? const Color(0xFF0C6B44) : const Color(0xFF7D857D),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _flashOn ? 'Flash aktif' : 'Flash mati',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF7D857D)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _manualInput(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ManualInputScreen()),
    );
    if (mounted) setState(() {});
  }

  Future<void> _takePhoto(BuildContext context) async {
    await _capture(context, ImageSource.camera);
  }

  Future<void> _pickFromGallery(BuildContext context) async {
    await _capture(context, ImageSource.gallery);
  }

  Future<void> _capture(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final XFile? file;
    try {
      file = await picker.pickImage(
        source: source,
        maxWidth: 2000,
        imageQuality: 90,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Gagal membuka kamera: $e'),
      ));
      return;
    }
    if (file == null) return;
    if (!context.mounted) return;
    await _runPipeline(context, file.path);
  }

  Future<void> _runPipeline(BuildContext context, String imagePath) async {
    // Layar proses → hasil.
    final result = await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProcessingScreen(imagePath: imagePath),
      ),
    );
    if (result == null || !context.mounted) return;
    await HistoryStore.instance.add(result);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ResultScreen(result: result)),
    );
  }
}

class _MiniButton extends StatelessWidget {
  const _MiniButton({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E2D8)),
            ),
            child: Icon(icon, size: 19, color: const Color(0xFF14231B)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 9.5, color: Color(0xFF5C6B62)),
          ),
        ],
      ),
    );
  }
}
