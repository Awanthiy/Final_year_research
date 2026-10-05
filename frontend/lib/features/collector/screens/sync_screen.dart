import 'package:flutter/material.dart';

import '../../../core/services/collection_service.dart';
import '../../../core/services/language_service.dart';

class SyncScreen extends StatefulWidget {
  const SyncScreen({super.key});

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  static const Color primaryGreen = Color(0xff0B6B2D);
  static const Color backgroundColor = Color(0xffF7F9F7);
  static const Color textDark = Color(0xff17211C);
  static const Color textGrey = Color(0xff667085);
  static const Color borderColor = Color(0xffE3E8E5);

  final LanguageService languageService = LanguageService.instance;

  bool get isSinhala => languageService.isSinhala;

  bool _isSyncing = false;
  int _pendingCount = 0;
  int _syncedToday = 0;
  String _lastSync = 'Not synced yet';

  @override
  void initState() {
    super.initState();
    languageService.addListener(_onLanguageChanged);
    _loadSyncData();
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

  Future<void> _loadSyncData() async {
    final pending = await CollectionService.getOfflineQueue();

    if (!mounted) return;

    setState(() {
      _pendingCount = pending.length;
    });
  }

  void _snack(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // =========================================================
  // SYNC NOW
  // =========================================================

  Future<void> _syncNow() async {
    if (_isSyncing) return;

    final pending = await CollectionService.getOfflineQueue();

    if (pending.isEmpty) {
      _snack(
        isSinhala
            ? 'සමමුහුර්ත කිරීමට අපේක්ෂිත වාර්තා නොමැත.'
            : 'There are no pending records to sync.',
      );
      return;
    }

    setState(() {
      _isSyncing = true;
    });

    try {
      final result = await CollectionService.syncOfflineQueue();

      if (!mounted) return;

      if (result['busy'] == true) {
        _snack(
          isSinhala
              ? 'සමමුහුර්ත කිරීම දැනටමත් සිදුවෙමින් පවතී.'
              : 'Sync is already in progress. Please wait.',
        );
      } else if (result['success'] == true) {
        final syncedCount = (result['synced_count'] as int?) ?? 0;
        final failedCount = (result['failed_count'] as int?) ?? 0;
        final remaining = await CollectionService.getOfflineQueue();

        if (!mounted) return;

        setState(() {
          _pendingCount = remaining.length;
          _syncedToday += syncedCount;
          _lastSync = _formatCurrentTime();
        });

        if (failedCount == 0) {
          _snack(
            isSinhala
                ? '$syncedCount එකතු කිරීම් සාර්ථකව සමමුහුර්ත කරන ලදී.'
                : '$syncedCount collection(s) synced successfully.',
          );
        } else {
          _snack(
            isSinhala
                ? '$syncedCount සමමුහුර්ත කරන ලදී, $failedCount අසාර්ථක විය.'
                : '$syncedCount synced, $failedCount failed.',
          );
        }
      } else if (result['offline'] == true) {
        _snack(
          isSinhala
              ? 'සේවාදායකයට සම්බන්ධ විය නොහැක. ඔබගේ වාර්තා තවමත් මෙම උපාංගයේ සුරක්ෂිතව ඇත.'
              : 'Unable to connect to the server. Your records are still saved on this device.',
        );
      } else if (result['status_code'] == 401) {
        _snack(
          isSinhala
              ? 'සැසිය කල් ඉකුත් වී ඇත. කරුණාකර නැවත පිවිසෙන්න.'
              : 'Session expired. Please login again.',
        );
      } else {
        _snack(
          result['message']?.toString() ??
              (isSinhala ? 'සමමුහුර්ත කිරීම අසාර්ථක විය.' : 'Sync failed'),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSyncing = false;
        });
      }
    }
  }

  String _formatCurrentTime() {
    final now = DateTime.now();

    final hour = now.hour == 0
        ? 12
        : now.hour > 12
            ? now.hour - 12
            : now.hour;

    final minute = now.minute.toString().padLeft(2, '0');
    final period = now.hour >= 12 ? 'PM' : 'AM';

    return isSinhala
        ? 'අද, $hour:$minute $period'
        : 'Today, $hour:$minute $period';
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              height: 56,
              width: double.infinity,
              alignment: Alignment.center,
              color: primaryGreen,
              child: Text(
                isSinhala ? 'දත්ත සමමුහුර්ත කිරීම' : 'Sync Data',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 32, 18, 24),
                child: Column(
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      isSinhala
                          ? 'ඔබගේ දත්ත සමමුහුර්ත කරන්න'
                          : 'Sync Your Data',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 25),
                      child: Text(
                        isSinhala
                            ? 'අන්තර්ජාල සම්බන්ධතාවයක් ඇති විට උපාංගයේ සුරකින ලද එකතු කිරීමේ වාර්තා සමමුහුර්ත කරන්න.'
                            : 'Sync your locally saved collection records when an internet connection is available.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.5,
                          color: textGrey,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatusCard(
                            title: isSinhala
                                ? 'අපේක්ෂිත වාර්තා'
                                : 'Pending Records',
                            value: _pendingCount.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatusCard(
                            title: isSinhala
                                ? 'අද සමමුහුර්ත කළ'
                                : 'Synced Today',
                            value: _syncedToday.toString(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isSinhala
                                      ? 'අවසන් සමමුහුර්ත කිරීම'
                                      : 'Last Sync',
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: textGrey,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _lastSync,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: textDark,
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
                                : _pendingCount == 0
                                    ? (isSinhala
                                        ? 'සමමුහුර්ත කර ඇත'
                                        : 'Synced')
                                    : (isSinhala
                                        ? 'අපේක්ෂිත'
                                        : 'Pending'),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: _pendingCount == 0
                                  ? primaryGreen
                                  : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isSyncing ? null : _syncNow,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryGreen,
                          disabledBackgroundColor:
                              primaryGreen.withOpacity(0.5),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _isSyncing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                isSinhala
                                    ? 'දැන් සමමුහුර්ත කරන්න'
                                    : 'Sync Now',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xffEEF7F1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Text(
                        isSinhala
                            ? 'අන්තර්ජාලය නොමැති විට සුරකින ලද එකතු කිරීමේ වාර්තා සාර්ථකව සමමුහුර්ත කරන තෙක් උපාංගයේම පවතිනු ඇත.'
                            : 'Collection records saved while offline will remain on the device until they are successfully synced.',
                        textAlign: TextAlign.left,
                        style: const TextStyle(
                          fontSize: 9,
                          height: 1.4,
                          color: textGrey,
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

  Widget _buildStatusCard({
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 17, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: primaryGreen,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 9, color: textGrey),
          ),
        ],
      ),
    );
  }
}