import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../../../core/services/collector_storage_service.dart';
import '../../../core/services/language_service.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({
    super.key,
  });

  @override
  State<SyncScreen> createState() =>
      _SyncScreenState();
}

class _SyncScreenState
    extends State<SyncScreen> {
  // =========================================================
  // API
  // =========================================================

  static const String apiBaseUrl =
      'http://10.0.2.2:5000';

  // If using a real Android phone, replace
  // 10.0.2.2 with your computer's local IP.
  //
  // Example:
  // http://192.168.1.10:5000

  // =========================================================
  // COLORS
  // =========================================================

  static const Color primaryGreen =
      Color(0xff0B6B2D);

  static const Color backgroundColor =
      Color(0xffF7F9F7);

  static const Color textDark =
      Color(0xff17211C);

  static const Color textGrey =
      Color(0xff667085);

  static const Color borderColor =
      Color(0xffE3E8E5);

  // =========================================================
  // LANGUAGE
  // =========================================================

  final LanguageService languageService =
      LanguageService.instance;

  bool get isSinhala =>
      languageService.isSinhala;

  // =========================================================
  // STATE
  // =========================================================

  bool _isSyncing = false;

  int _pendingCount = 0;

  int _syncedToday = 0;

  String _lastSync =
      'Not synced yet';

  // =========================================================
  // INIT
  // =========================================================

  @override
  void initState() {
    super.initState();

    languageService.addListener(
      _onLanguageChanged,
    );

    _loadSyncData();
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
  // LOAD DATA
  // =========================================================

  Future<void> _loadSyncData() async {
    final pending =
        await CollectorStorageService
            .getPendingCollections();

    if (!mounted) {
      return;
    }

    setState(() {
      _pendingCount =
          pending.length;
    });
  }

  // =========================================================
  // SYNC NOW
  // =========================================================

  Future<void> _syncNow() async {
    if (_isSyncing) {
      return;
    }

    final pending =
        await CollectorStorageService
            .getPendingCollections();

    // -------------------------------------------------------
    // NO DATA
    // -------------------------------------------------------

    if (pending.isEmpty) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'සමමුහුර්ත කිරීමට අපේක්ෂිත වාර්තා නොමැත.'
                : 'There are no pending records to sync.',
          ),
        ),
      );

      return;
    }

    // -------------------------------------------------------
    // GET TOKEN
    // -------------------------------------------------------

    final token =
        await CollectorStorageService
            .getToken();

    if (
      token == null ||
      token.isEmpty
    ) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'ඔබගේ සැසිය කල් ඉකුත් වී ඇත. කරුණාකර නැවත පිවිසෙන්න.'
                : 'Your session has expired. Please login again.',
          ),
        ),
      );

      return;
    }

    // -------------------------------------------------------
    // START SYNC
    // -------------------------------------------------------

    setState(() {
      _isSyncing = true;
    });

    try {
      final response =
          await http.post(
        Uri.parse(
          '$apiBaseUrl/api/collections/sync',
        ),
        headers: {
          'Content-Type':
              'application/json',
          'Authorization':
              'Bearer $token',
        },
        body: jsonEncode({
          'collections': pending,
        }),
      );

      // -----------------------------------------------------
      // PARSE RESPONSE
      // -----------------------------------------------------

      Map<String, dynamic>
          responseData = {};

      try {
        final decoded =
            jsonDecode(
          response.body,
        );

        if (decoded
            is Map<String, dynamic>) {
          responseData = decoded;
        }
      } catch (_) {}

      // -----------------------------------------------------
      // SUCCESS
      // -----------------------------------------------------

      if (
        response.statusCode == 200 &&
        responseData['success'] == true
      ) {
        final synced =
            responseData['synced'];

        final failed =
            responseData['failed'];

        final syncedList = synced is List
            ? synced
            : [];

        final failedList = failed is List
            ? failed
            : [];

        // ---------------------------------------------------
        // GET LOCAL IDS OF SUCCESSFUL RECORDS
        // ---------------------------------------------------

        final List<String>
            syncedLocalIds = [];

        for (
          final item
              in syncedList
        ) {
          if (
            item
                is Map<String, dynamic>
          ) {
            final localId =
                item['local_id'];

            if (
              localId != null
            ) {
              syncedLocalIds.add(
                localId.toString(),
              );
            }
          }
        }

        // ---------------------------------------------------
        // REMOVE SUCCESSFUL LOCAL RECORDS
        // ---------------------------------------------------

        if (
          syncedLocalIds.isNotEmpty
        ) {
          await CollectorStorageService
              .removeSyncedCollections(
            syncedLocalIds,
          );
        }

        // ---------------------------------------------------
        // UPDATE UI
        // ---------------------------------------------------

        final remaining =
            await CollectorStorageService
                .getPendingCollections();

        if (!mounted) {
          return;
        }

        setState(() {
          _pendingCount =
              remaining.length;

          _syncedToday +=
              syncedList.length;

          _lastSync =
              _formatCurrentTime();
        });

        // ---------------------------------------------------
        // MESSAGE
        // ---------------------------------------------------

        if (
          failedList.isEmpty
        ) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            SnackBar(
              content: Text(
                isSinhala
                    ? '${syncedList.length} එකතු කිරීම් සාර්ථකව සමමුහුර්ත කරන ලදී.'
                    : '${syncedList.length} collection(s) synced successfully.',
              ),
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(
            SnackBar(
              content: Text(
                isSinhala
                    ? '${syncedList.length} සමමුහුර්ත කරන ලදී, ${failedList.length} අසාර්ථක විය.'
                    : '${syncedList.length} synced, '
                      '${failedList.length} failed.',
              ),
            ),
          );
        }
      } else if (
        response.statusCode == 401
      ) {
        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(
              isSinhala
                  ? 'සැසිය කල් ඉකුත් වී ඇත. කරුණාකර නැවත පිවිසෙන්න.'
                  : 'Session expired. Please login again.',
            ),
          ),
        );
      } else {
        final message =
            responseData['message']
                ?.toString() ??
            (isSinhala
                ? 'සමමුහුර්ත කිරීම අසාර්ථක විය.'
                : 'Sync failed');

        if (!mounted) {
          return;
        }

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: Text(
              message,
            ),
          ),
        );
      }
    } catch (error) {
      // -----------------------------------------------------
      // NETWORK ERROR
      // -----------------------------------------------------

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(
        SnackBar(
          content: Text(
            isSinhala
                ? 'සේවාදායකයට සම්බන්ධ විය නොහැක. ඔබගේ වාර්තා තවමත් මෙම උපාංගයේ සුරක්ෂිතව ඇත.'
                : 'Unable to connect to the server. '
                  'Your records are still saved on this device.',
          ),
        ),
      );
    } finally {
      if (!mounted) {
        return;
      }

      setState(() {
        _isSyncing = false;
      });
    }
  }

  // =========================================================
  // CURRENT TIME
  // =========================================================

  String _formatCurrentTime() {
    final now =
        DateTime.now();

    final hour =
        now.hour == 0
            ? 12
            : now.hour > 12
                ? now.hour - 12
                : now.hour;

    final minute =
        now.minute
            .toString()
            .padLeft(2, '0');

    final period =
        now.hour >= 12
            ? 'PM'
            : 'AM';

    return isSinhala
        ? 'අද, $hour:$minute $period'
        : 'Today, $hour:$minute $period';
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
          backgroundColor,

      body: SafeArea(
        child: Column(
          children: [
            // =================================================
            // HEADER
            // =================================================

            Container(
              height: 56,
              width:
                  double.infinity,
              alignment:
                  Alignment.center,
              decoration:
                  const BoxDecoration(
                color:
                    primaryGreen,
              ),
              child:
                  Text(
                isSinhala
                    ? 'දත්ත සමමුහුර්ත කිරීම'
                    : 'Sync Data',
                style:
                    const TextStyle(
                  fontSize: 15,
                  fontWeight:
                      FontWeight.w700,
                  color:
                      Colors.white,
                ),
              ),
            ),

            // =================================================
            // BODY
            // =================================================

            Expanded(
              child:
                  SingleChildScrollView(
                padding:
                    const EdgeInsets
                        .fromLTRB(
                  18,
                  32,
                  18,
                  24,
                ),
                child:
                    Column(
                  children: [
                    const SizedBox(
                      height: 12,
                    ),

                    // =========================================
                    // TITLE
                    // =========================================

                    Text(
                      isSinhala
                          ? 'ඔබගේ දත්ත සමමුහුර්ත කරන්න'
                          : 'Sync Your Data',
                      style:
                          const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight
                                .w700,
                        color:
                            textDark,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    Padding(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 25,
                      ),
                      child:
                          Text(
                        isSinhala
                            ? 'අන්තර්ජාල සම්බන්ධතාවයක් ඇති විට උපාංගයේ සුරකින ලද එකතු කිරීමේ වාර්තා සමමුහුර්ත කරන්න.'
                            : 'Sync your locally saved collection records when an internet connection is available.',
                        textAlign:
                            TextAlign
                                .center,
                        style:
                            const TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color:
                              textGrey,
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 30,
                    ),

                    // =========================================
                    // STATUS CARDS
                    // =========================================

                    Row(
                      children: [
                        Expanded(
                          child:
                              _buildStatusCard(
                            title:
                                isSinhala
                                    ? 'අපේක්ෂිත වාර්තා'
                                    : 'Pending Records',
                            value:
                                _pendingCount
                                    .toString(),
                          ),
                        ),

                        const SizedBox(
                          width: 12,
                        ),

                        Expanded(
                          child:
                              _buildStatusCard(
                            title:
                                isSinhala
                                    ? 'අද සමමුහුර්ත කළ'
                                    : 'Synced Today',
                            value:
                                _syncedToday
                                    .toString(),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    // =========================================
                    // LAST SYNC
                    // =========================================

                    Container(
                      width:
                          double.infinity,
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration:
                          BoxDecoration(
                        color:
                            Colors.white,
                        borderRadius:
                            BorderRadius
                                .circular(
                          10,
                        ),
                        border:
                            Border.all(
                          color:
                              borderColor,
                        ),
                      ),
                      child:
                          Row(
                        children: [
                          Expanded(
                            child:
                                Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,
                              children: [
                                Text(
                                  isSinhala
                                      ? 'අවසන් සමමුහුර්ත කිරීම'
                                      : 'Last Sync',
                                  style:
                                      const TextStyle(
                                    fontSize:
                                        9,
                                    color:
                                        textGrey,
                                  ),
                                ),

                                const SizedBox(
                                  height: 4,
                                ),

                                Text(
                                  _lastSync,
                                  style:
                                      const TextStyle(
                                    fontSize:
                                        11,
                                    fontWeight:
                                        FontWeight
                                            .w600,
                                    color:
                                        textDark,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            _isSyncing
                                ? (isSinhala
                                    ? 'සමමුහුර්ත කරමින්...'
                                    : 'Syncing...')
                                : _pendingCount ==
                                        0
                                    ? (isSinhala
                                        ? 'සමමුහුර්ත කර ඇත'
                                        : 'Synced')
                                    : (isSinhala
                                        ? 'අපේක්ෂිත'
                                        : 'Pending'),
                            style:
                                TextStyle(
                              fontSize:
                                  9,
                              fontWeight:
                                  FontWeight
                                      .w700,
                              color:
                                  _pendingCount ==
                                          0
                                      ? primaryGreen
                                      : Colors
                                          .orange,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    // =========================================
                    // SYNC BUTTON
                    // =========================================

                    SizedBox(
                      width:
                          double.infinity,
                      height: 48,
                      child:
                          ElevatedButton(
                        onPressed:
                            _isSyncing
                                ? null
                                : _syncNow,
                        style:
                            ElevatedButton
                                .styleFrom(
                          backgroundColor:
                              primaryGreen,
                          disabledBackgroundColor:
                              primaryGreen
                                  .withOpacity(
                            0.5,
                          ),
                          foregroundColor:
                              Colors.white,
                          elevation:
                              0,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius
                                    .circular(
                              10,
                            ),
                          ),
                        ),
                        child:
                            _isSyncing
                                ? const SizedBox(
                                    width:
                                        18,
                                    height:
                                        18,
                                    child:
                                        CircularProgressIndicator(
                                      strokeWidth:
                                          2,
                                      color:
                                          Colors.white,
                                    ),
                                  )
                                : Text(
                                    isSinhala
                                        ? 'දැන් සමමුහුර්ත කරන්න'
                                        : 'Sync Now',
                                    style:
                                        const TextStyle(
                                      fontSize:
                                          12,
                                      fontWeight:
                                          FontWeight
                                              .w700,
                                    ),
                                  ),
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    // =========================================
                    // INFORMATION
                    // =========================================

                    Container(
                      width:
                          double.infinity,
                      padding:
                          const EdgeInsets
                              .all(
                        12,
                      ),
                      decoration:
                          BoxDecoration(
                        color:
                            const Color(
                          0xffEEF7F1,
                        ),
                        borderRadius:
                            BorderRadius
                                .circular(
                          9,
                        ),
                      ),
                      child:
                          Text(
                        isSinhala
                            ? 'අන්තර්ජාලය නොමැති විට සුරකින ලද එකතු කිරීමේ වාර්තා සාර්ථකව සමමුහුර්ත කරන තෙක් උපාංගයේම පවතිනු ඇත.'
                            : 'Collection records saved while offline will remain on the device until they are successfully synced.',
                        textAlign:
                            TextAlign
                                .left,
                        style:
                            const TextStyle(
                          fontSize: 9,
                          height: 1.4,
                          color:
                              textGrey,
                        ),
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

  // =========================================================
  // STATUS CARD
  // =========================================================

  Widget _buildStatusCard({
    required String title,
    required String value,
  }) {
    return Container(
      padding:
          const EdgeInsets
              .symmetric(
        vertical: 17,
        horizontal: 12,
      ),
      decoration:
          BoxDecoration(
        color:
            Colors.white,
        borderRadius:
            BorderRadius.circular(
          10,
        ),
        border:
            Border.all(
          color:
              borderColor,
        ),
      ),
      child:
          Column(
        children: [
          Text(
            value,
            style:
                const TextStyle(
              fontSize: 19,
              fontWeight:
                  FontWeight
                      .w800,
              color:
                  primaryGreen,
            ),
          ),

          const SizedBox(
            height: 5,
          ),

          Text(
            title,
            textAlign:
                TextAlign.center,
            style:
                const TextStyle(
              fontSize: 9,
              color:
                  textGrey,
            ),
          ),
        ],
      ),
    );
  }
}
