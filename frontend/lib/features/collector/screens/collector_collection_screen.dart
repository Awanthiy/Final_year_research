import 'package:flutter/material.dart';

import 'new_collection_screen.dart';
import 'qr_scanner_screen.dart';
import '../../../core/services/collector_collection_service.dart';
import '../../../core/services/language_service.dart';

class CollectorCollectionScreen extends StatefulWidget {
  const CollectorCollectionScreen({
    super.key,
  });

  static const Color primaryGreen =
      Color(0xff0B6B2D);

  static const Color backgroundColor =
      Color(0xffF8FAF9);

  static const Color textDark =
      Color(0xff172033);

  static const Color textGrey =
      Color(0xff667085);

  static const Color borderColor =
      Color(0xffE6EBE7);

  static const Color lightGreen =
      Color(0xffEEF7F1);

  @override
  State<CollectorCollectionScreen> createState() =>
      _CollectorCollectionScreenState();
}

class _CollectorCollectionScreenState
    extends State<CollectorCollectionScreen> {
  LanguageService get languageService =>
      LanguageService.instance;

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

  // =========================================================
  // SCAN QR CODE
  // =========================================================

  Future<void> _scanQrCode(
    BuildContext context,
  ) async {
    final String? farmerId =
        await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            const QrScannerScreen(),
      ),
    );

    if (!context.mounted) return;

    if (farmerId == null ||
        farmerId.trim().isEmpty) {
      return;
    }

    // =======================================================
    // LOADING
    // =======================================================

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return const Center(
          child: CircularProgressIndicator(
            color:
                CollectorCollectionScreen
                    .primaryGreen,
          ),
        );
      },
    );

    try {
      // =====================================================
      // FIND FARMER
      // =====================================================

      final result =
          await CollectorCollectionService
              .findFarmer(
        farmerId.trim(),
      );

      if (!context.mounted) return;

      // Close loading
      Navigator.of(context).pop();

      // =====================================================
      // ERROR
      // =====================================================

      if (result['success'] != true) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              result['message']?.toString() ??
                  (isSinhala
                      ? 'ගොවියා සොයාගත නොහැක.'
                      : 'Farmer not found.'),
            ),
            backgroundColor:
                const Color(0xffD92D20),
          ),
        );

        return;
      }

      // =====================================================
      // FARMER DATA
      // =====================================================

      final farmer =
          Map<String, dynamic>.from(
        result['farmer'] ?? {},
      );

      final String backendFarmerId =
          farmer['farmer_id']
                  ?.toString() ??
              farmerId.trim();

      final String farmerName =
          farmer['full_name']
                  ?.toString() ??
              'Unknown Farmer';

      final String district =
          farmer['district']
                  ?.toString() ??
              '';

      // =====================================================
      // OPEN NEW COLLECTION
      // =====================================================

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) =>
              NewCollectionScreen(
            farmerId:
                backendFarmerId,
            farmerName:
                farmerName,
            district:
                district,
          ),
        ),
      );
    } catch (error) {
      if (!context.mounted) return;

      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'ගොවියා සොයාගත නොහැක.'
                : 'Unable to find farmer.',
          ),
          backgroundColor:
              const Color(0xffD92D20),
        ),
      );
    }
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          CollectorCollectionScreen
              .backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // =================================================
            // HEADER
            // =================================================

            Container(
              height: 56,
              width: double.infinity,
              alignment:
                  Alignment.center,
              color:
                  CollectorCollectionScreen
                      .primaryGreen,
              child: Text(
                isSinhala
                    ? 'එකතු කිරීමක් එක් කරන්න'
                    : 'Add Collection',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),

            // =================================================
            // BODY
            // =================================================

            Expanded(
              child:
                  SingleChildScrollView(
                physics:
                    const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.fromLTRB(
                  22,
                  32,
                  22,
                  24,
                ),
                child: Column(
                  children: [
                    // =========================================
                    // QR VISUAL
                    // =========================================

                    Container(
                      width: 205,
                      height: 205,
                      padding:
                          const EdgeInsets.all(
                        22,
                      ),
                      decoration:
                          BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(
                          18,
                        ),
                        border:
                            Border.all(
                          color:
                              CollectorCollectionScreen
                                  .borderColor,
                        ),
                      ),
                      child: Stack(
                        alignment:
                            Alignment.center,
                        children: [
                          const Positioned(
                            left: 0,
                            top: 0,
                            child:
                                _ScanCorner(
                              top: true,
                              left: true,
                            ),
                          ),

                          const Positioned(
                            right: 0,
                            top: 0,
                            child:
                                _ScanCorner(
                              top: true,
                              left: false,
                            ),
                          ),

                          const Positioned(
                            left: 0,
                            bottom: 0,
                            child:
                                _ScanCorner(
                              top: false,
                              left: true,
                            ),
                          ),

                          const Positioned(
                            right: 0,
                            bottom: 0,
                            child:
                                _ScanCorner(
                              top: false,
                              left: false,
                            ),
                          ),

                          const Icon(
                            Icons
                                .qr_code_2_rounded,
                            size: 92,
                            color:
                                CollectorCollectionScreen
                                    .primaryGreen,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 18,
                    ),

                    // =========================================
                    // TITLE
                    // =========================================

                    Text(
                      isSinhala
                          ? 'ගොවි QR කේතය ස්කෑන් කරන්න'
                          : 'Scan Farmer QR Code',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight:
                            FontWeight.w700,
                        color:
                            CollectorCollectionScreen
                                .textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 7,
                    ),

                    Padding(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 18,
                      ),
                      child: Text(
                        isSinhala
                            ? 'ඉක්මන් හඳුනාගැනීම සඳහා ගොවි QR කේතය ස්කෑන් කරන්න හෝ ගොවි ID එක භාවිතයෙන් සොයන්න.'
                            : 'Scan the farmer QR code for quick identification or search using the Farmer ID.',
                        textAlign:
                            TextAlign.center,
                        style:
                            const TextStyle(
                          fontSize: 10.5,
                          height: 1.5,
                          color:
                              CollectorCollectionScreen
                                  .textGrey,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 28,
                    ),

                    // =========================================
                    // SCAN BUTTON
                    // =========================================

                    SizedBox(
                      width:
                          double.infinity,
                      height: 50,
                      child:
                          ElevatedButton(
                        onPressed: () =>
                            _scanQrCode(
                          context,
                        ),
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              CollectorCollectionScreen
                                  .primaryGreen,
                          foregroundColor:
                              Colors.white,
                          elevation: 0,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              9,
                            ),
                          ),
                        ),
                        child:
                            Text(
                          isSinhala
                              ? 'QR කේතය ස්කෑන් කරන්න'
                              : 'Scan QR Code',
                          style:
                              const TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                FontWeight
                                    .w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // =========================================
                    // SEARCH BUTTON
                    // =========================================

                    SizedBox(
                      width:
                          double.infinity,
                      height: 50,
                      child:
                          OutlinedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const NewCollectionScreen(),
                            ),
                          );
                        },
                        style:
                            OutlinedButton
                                .styleFrom(
                          foregroundColor:
                              CollectorCollectionScreen
                                  .primaryGreen,
                          side:
                              const BorderSide(
                            color:
                                CollectorCollectionScreen
                                    .primaryGreen,
                            width: 1,
                          ),
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              9,
                            ),
                          ),
                        ),
                        child:
                            Text(
                          isSinhala
                              ? 'ගොවියා සොයන්න'
                              : 'Search Farmer',
                          style:
                              const TextStyle(
                            fontSize: 11.5,
                            fontWeight:
                                FontWeight
                                    .w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    // =========================================
                    // INFO BOX
                    // =========================================

                    Container(
                      width:
                          double.infinity,
                      padding:
                          const EdgeInsets.all(
                        12,
                      ),
                      decoration:
                          BoxDecoration(
                        color:
                            CollectorCollectionScreen
                                .lightGreen,
                        borderRadius:
                            BorderRadius.circular(
                          9,
                        ),
                      ),
                      child:
                          Row(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          const Icon(
                            Icons
                                .info_outline_rounded,
                            size: 17,
                            color:
                                CollectorCollectionScreen
                                    .primaryGreen,
                          ),

                          const SizedBox(
                            width: 8,
                          ),

                          Expanded(
                            child: Text(
                              isSinhala
                                  ? 'වේගවත් හඳුනාගැනීම සඳහා ගොවි QR කේතය ස්කෑන් කරන්න. QR කේතය නොමැති නම්, Farmer ID එක අතින් ඇතුළත් කිරීමට Search Farmer භාවිතා කරන්න.'
                                  : 'Scan the farmer QR code for faster identification. If the QR code is unavailable, use Search Farmer to enter the Farmer ID manually.',
                              style:
                                  const TextStyle(
                                fontSize: 9,
                                height: 1.45,
                                color:
                                    CollectorCollectionScreen
                                        .textGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================
// QR SCAN CORNERS
// =============================================================

class _ScanCorner
    extends StatelessWidget {
  final bool top;
  final bool left;

  const _ScanCorner({
    required this.top,
    required this.left,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    const Color green =
        Color(0xff0B6B2D);

    return SizedBox(
      width: 34,
      height: 34,
      child: DecoratedBox(
        decoration:
            BoxDecoration(
          border: Border(
            top: top
                ? const BorderSide(
                    color: green,
                    width: 2,
                  )
                : BorderSide.none,

            bottom: !top
                ? const BorderSide(
                    color: green,
                    width: 2,
                  )
                : BorderSide.none,

            left: left
                ? const BorderSide(
                    color: green,
                    width: 2,
                  )
                : BorderSide.none,

            right: !left
                ? const BorderSide(
                    color: green,
                    width: 2,
                  )
                : BorderSide.none,
          ),
        ),
      ),
    );
  }
}
