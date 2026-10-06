import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:zxing2/qrcode.dart';

import '../../../core/services/language_service.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final LanguageService languageService = LanguageService.instance;

  bool _scanned = false;
  bool _loading = false;

  bool get isSinhala => languageService.isSinhala;

  // mobile_scanner camera support: Android, iOS, macOS, Web only
  bool get _cameraSupported =>
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  @override
  void initState() {
    super.initState();
    languageService.addListener(_onLanguageChanged);
  }

  @override
  void dispose() {
    languageService.removeListener(_onLanguageChanged);
    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void _finish(String value) {
    if (_scanned) return;
    _scanned = true;
    Navigator.pop(context, value.trim());
  }

  // =====================================================
  // IMAGE UPLOAD
  // =====================================================

  Future<void> _pickImage() async {
    final FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.image,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    setState(() => _loading = true);

    try {
      final PlatformFile file = result.files.first;

      Uint8List? bytes = file.bytes;

      if (bytes == null && file.path != null) {
        bytes = await File(file.path!).readAsBytes();
      }

      if (bytes == null) throw Exception('No image data');

      final String? text = _decodeQr(bytes);

      if (text != null && text.trim().isNotEmpty) {
        _finish(text);
        return;
      }

      _showMessage(
        isSinhala
            ? 'රූපයේ QR කේතයක් හමු නොවීය'
            : 'No QR code found in the image',
      );
    } catch (_) {
      _showMessage(
        isSinhala
            ? 'රූපය කියවීමට නොහැකි විය'
            : 'Could not read the image',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String? _decodeQr(Uint8List bytes) {
    final img.Image? decoded = img.decodeImage(bytes);
    if (decoded == null) return null;

    // Try original size first, then a larger version (helps small QR images)
    final List<img.Image> attempts = [
      decoded,
      if (decoded.width < 600)
        img.copyResize(
          decoded,
          width: decoded.width * 3,
          interpolation: img.Interpolation.nearest,
        ),
    ];

    for (final image in attempts) {
      final String? text = _tryDecode(image);
      if (text != null) return text;
    }

    return null;
  }

  String? _tryDecode(img.Image image) {
    try {
      final rgba = image.convert(numChannels: 4);

      final Int32List pixels = rgba
          .getBytes(order: img.ChannelOrder.abgr)
          .buffer
          .asInt32List();

      final source = RGBLuminanceSource(image.width, image.height, pixels);
      final bitmap = BinaryBitmap(HybridBinarizer(source));

      return QRCodeReader().decode(bitmap).text;
    } catch (_) {
      return null;
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // =====================================================
  // UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xff0B6B2D),
        foregroundColor: Colors.white,
        title: Text(
          isSinhala ? 'ගොවි QR කේතය ස්කෑන් කරන්න' : 'Scan Farmer QR',
        ),
        actions: [
          IconButton(
            tooltip: isSinhala ? 'රූපයක් උඩුගත කරන්න' : 'Upload image',
            icon: const Icon(Icons.image_outlined),
            onPressed: _loading ? null : _pickImage,
          ),
        ],
      ),
      body: _cameraSupported ? _cameraBody() : _uploadOnlyBody(),
    );
  }

  Widget _cameraBody() {
    return Stack(
      alignment: Alignment.center,
      children: [
        MobileScanner(
          onDetect: (capture) {
            if (_scanned) return;

            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isEmpty) return;

            final String? value = barcodes.first.rawValue;
            if (value == null || value.trim().isEmpty) return;

            _finish(value);
          },
        ),

        // Scanner box
        Container(
          width: 260,
          height: 260,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white, width: 3),
            borderRadius: BorderRadius.circular(18),
          ),
        ),

        // Instruction
        Positioned(
          bottom: 130,
          left: 30,
          right: 30,
          child: Text(
            isSinhala
                ? 'ගොවි QR කේතය කොටුව තුළට තබන්න'
                : 'Place the farmer QR code inside the box',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

        // Upload button
        Positioned(
          bottom: 60,
          child: ElevatedButton.icon(
            onPressed: _loading ? null : _pickImage,
            icon: const Icon(Icons.upload_file),
            label: Text(
              isSinhala ? 'රූපයක් උඩුගත කරන්න' : 'Upload QR image',
            ),
          ),
        ),

        if (_loading) const CircularProgressIndicator(),
      ],
    );
  }

  // Windows / Linux: camera scanning not supported, upload only
  Widget _uploadOnlyBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_2, color: Colors.white, size: 90),
            const SizedBox(height: 16),
            Text(
              isSinhala
                  ? 'මෙම උපාංගයේ කැමරා ස්කෑන් සහාය නොදක්වයි. QR රූපයක් උඩුගත කරන්න.'
                  : 'Camera scanning is not available on this device. Upload a QR image instead.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 14),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loading ? null : _pickImage,
              icon: const Icon(Icons.upload_file),
              label: Text(
                isSinhala ? 'රූපයක් තෝරන්න' : 'Choose image',
              ),
            ),
            if (_loading) ...[
              const SizedBox(height: 20),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}