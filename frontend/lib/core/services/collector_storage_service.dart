import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CollectorStorageService {
  // =========================================================
  // STORAGE KEYS
  // =========================================================

  static const String _tokenKey = 'collector_token';

  static const String _collectorKey = 'collector_data';

  static const String _pendingCollectionsKey =
      'pending_collections';

  static const String _syncedTodayKey =
      'synced_today_count';

  static const String _lastSyncKey =
      'last_sync_time';

  // =========================================================
  // SESSION
  // =========================================================

  static Future<void> saveSession({
    required String token,
    required Map<String, dynamic> collector,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _tokenKey,
      token,
    );

    await prefs.setString(
      _collectorKey,
      jsonEncode(collector),
    );
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _tokenKey,
      token,
    );
  }

  static Future<Map<String, dynamic>?> getCollector() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(_collectorKey);

    if (data == null || data.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(data);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> saveCollector(
    Map<String, dynamic> collector,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _collectorKey,
      jsonEncode(collector),
    );
  }

  // =========================================================
  // PENDING COLLECTIONS
  // =========================================================

  static Future<void> savePendingCollection(
    Map<String, dynamic> collection,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final pending = await getPendingCollections();

    // -------------------------------------------------------
    // Make sure every offline record has a local_id
    // -------------------------------------------------------

    final Map<String, dynamic> record =
        Map<String, dynamic>.from(collection);

    if (record['local_id'] == null ||
        record['local_id'].toString().trim().isEmpty) {
      record['local_id'] =
          'LOCAL-${DateTime.now().microsecondsSinceEpoch}';
    }

    // -------------------------------------------------------
    // Prevent duplicate local records
    // -------------------------------------------------------

    final localId = record['local_id'].toString();

    final alreadyExists = pending.any(
      (item) =>
          item['local_id']?.toString() == localId,
    );

    if (alreadyExists) {
      return;
    }

    pending.add(record);

    await prefs.setString(
      _pendingCollectionsKey,
      jsonEncode(pending),
    );
  }

  static Future<List<Map<String, dynamic>>>
      getPendingCollections() async {
    final prefs = await SharedPreferences.getInstance();

    final data = prefs.getString(
      _pendingCollectionsKey,
    );

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(data);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .whereType<Map>()
          .map(
            (item) => Map<String, dynamic>.from(item),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  static Future<int> getPendingCount() async {
    final pending = await getPendingCollections();

    return pending.length;
  }

  // =========================================================
  // GET SINGLE PENDING COLLECTION
  // =========================================================

  static Future<Map<String, dynamic>?>
      getPendingCollectionById(
    String localId,
  ) async {
    final pending = await getPendingCollections();

    for (final collection in pending) {
      if (collection['local_id']?.toString() == localId) {
        return collection;
      }
    }

    return null;
  }

  // =========================================================
  // UPDATE PENDING COLLECTION
  // =========================================================

  static Future<bool> updatePendingCollection(
    String localId,
    Map<String, dynamic> updatedCollection,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final pending = await getPendingCollections();

    final index = pending.indexWhere(
      (collection) =>
          collection['local_id']?.toString() == localId,
    );

    if (index == -1) {
      return false;
    }

    final updated =
        Map<String, dynamic>.from(updatedCollection);

    // Always preserve local_id
    updated['local_id'] = localId;

    pending[index] = updated;

    await prefs.setString(
      _pendingCollectionsKey,
      jsonEncode(pending),
    );

    return true;
  }

  // =========================================================
  // REMOVE ONE PENDING COLLECTION
  // =========================================================

  static Future<bool> removePendingCollection(
    String localId,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final pending = await getPendingCollections();

    final originalLength = pending.length;

    pending.removeWhere(
      (collection) =>
          collection['local_id']?.toString() == localId,
    );

    if (pending.length == originalLength) {
      return false;
    }

    await prefs.setString(
      _pendingCollectionsKey,
      jsonEncode(pending),
    );

    return true;
  }

  // =========================================================
  // REMOVE SYNCED COLLECTIONS
  // =========================================================

  static Future<void> removeSyncedCollections(
    List<String> localIds,
  ) async {
    if (localIds.isEmpty) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    final pending = await getPendingCollections();

    final remaining = pending.where(
      (collection) {
        final localId =
            collection['local_id']?.toString();

        return !localIds.contains(localId);
      },
    ).toList();

    await prefs.setString(
      _pendingCollectionsKey,
      jsonEncode(remaining),
    );
  }

  // =========================================================
  // CLEAR PENDING COLLECTIONS
  // =========================================================

  static Future<void> clearPendingCollections() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(
      _pendingCollectionsKey,
    );
  }

  // =========================================================
  // SYNC STATISTICS
  // =========================================================

  static Future<int> getSyncedTodayCount() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(_syncedTodayKey) ?? 0;
  }

  static Future<void> saveSyncedTodayCount(
    int count,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      _syncedTodayKey,
      count,
    );
  }

  static Future<void> incrementSyncedTodayCount(
    int amount,
  ) async {
    if (amount <= 0) {
      return;
    }

    final current =
        await getSyncedTodayCount();

    await saveSyncedTodayCount(
      current + amount,
    );
  }

  // =========================================================
  // LAST SYNC TIME
  // =========================================================

  static Future<String?> getLastSyncTime() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_lastSyncKey);
  }

  static Future<void> saveLastSyncTime(
    String time,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _lastSyncKey,
      time,
    );
  }

  // =========================================================
  // CLEAR SYNC STATISTICS
  // =========================================================

  static Future<void> clearSyncStatistics() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_syncedTodayKey);
    await prefs.remove(_lastSyncKey);
  }

  // =========================================================
  // REMOVE TOKEN
  // =========================================================

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
  }

  // =========================================================
  // REMOVE COLLECTOR
  // =========================================================

  static Future<void> removeCollector() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_collectorKey);
  }

  // =========================================================
  // CLEAR SESSION
  // =========================================================

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_collectorKey);
  }

  // =========================================================
  // CLEAR EVERYTHING
  // =========================================================

  static Future<void> clearAllStorage() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_collectorKey);
    await prefs.remove(_pendingCollectionsKey);
    await prefs.remove(_syncedTodayKey);
    await prefs.remove(_lastSyncKey);
  }

  // =========================================================
  // TEST OFFLINE COLLECTION
  // =========================================================
  //
  // This is ONLY for testing the Sync screen.
  //
  // It creates a local pending record without calling
  // the backend.
  //
  // After calling this:
  //
  // Pending Records = 1
  //
  // Then press "Sync Now".
  //
  // =========================================================

  static Future<void> createTestPendingCollection() async {
    final localId =
        'LOCAL-${DateTime.now().microsecondsSinceEpoch}';

    final collection = <String, dynamic>{
      'local_id': localId,
      'collection_id': localId,
      'farmer_id': 'FRM00013',
      'farmer_name': 'Sarath Kulathissa',
      'collection_date':
          DateTime.now().toIso8601String().split('T').first,
      'gross_weight': 20.0,
      'bag_count': 1,
      'bag_deduction': 1.0,
      'other_deduction': 0.0,
      'total_deduction': 1.0,
      'net_weight': 19.0,
      'rate': 116.0,
      'estimated_value': 2204.0,
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    };

    await savePendingCollection(collection);
  }
}