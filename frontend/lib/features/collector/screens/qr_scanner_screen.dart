import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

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

  bool _scanned = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xff0B6B2D),
        foregroundColor: Colors.white,
        title: const Text(
          'Scan Farmer QR',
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

          // Scanner box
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

          Positioned(
            bottom: 80,
            left: 30,
            right: 30,
            child: Text(
              'Place the farmer QR code inside the box',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}