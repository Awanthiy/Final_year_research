import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/services/language_service.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({
    super.key,
  });

  @override
  State<QrScannerScreen> createState() =>
      _QrScannerScreenState();
}

class _QrScannerScreenState
    extends State<QrScannerScreen> {
  final LanguageService languageService =
      LanguageService.instance;

  bool _scanned = false;

  bool get isSinhala =>
      languageService.isSinhala;

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );
  }

  @override
  void dispose() {
    languageService.removeListener(
      _onLanguageChanged,
    );

    super.dispose();
  }

  void _onLanguageChanged() {
    if (!mounted) return;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      appBar: AppBar(
        backgroundColor:
            const Color(0xff0B6B2D),
        foregroundColor: Colors.white,

        title: Text(
          isSinhala
              ? 'ගොවි QR කේතය ස්කෑන් කරන්න'
              : 'Scan Farmer QR',
        ),
      ),

      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(
            onDetect: (capture) {
              if (_scanned) return;

              final List<Barcode> barcodes =
                  capture.barcodes;

              if (barcodes.isEmpty) return;

              final String? value =
                  barcodes.first.rawValue;

              if (value == null ||
                  value.trim().isEmpty) {
                return;
              }

              _scanned = true;

              Navigator.pop(
                context,
                value.trim(),
              );
            },
          ),

          // =====================================================
          // SCANNER BOX
          // =====================================================

          Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(
                color: Colors.white,
                width: 3,
              ),
              borderRadius:
                  BorderRadius.circular(18),
            ),
          ),

          // =====================================================
          // SCANNER INSTRUCTION
          // =====================================================

          Positioned(
            bottom: 80,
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
                fontWeight:
                    FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}