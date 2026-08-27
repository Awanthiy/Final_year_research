import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CollectorLocalStorageService {
  // =========================================================
  // STORAGE KEY
  // =========================================================

  static const String _pendingCollectionsKey =
      'collector_pending_collections';

  // =========================================================
  // SAVE PENDING COLLECTION
  // =========================================================
  //
  // Used when there is no internet connection.
  //
  // The collection is stored locally on the device and can
  // later be uploaded using the Sync Now button.
  // =========================================================

  static Future<bool> savePendingCollection(
    Map<String, dynamic> collection,
  ) async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final existing =
          await getPendingCollections();

      // -------------------------------------------------------
      // CREATE LOCAL ID
      // -------------------------------------------------------

      final localId =
          collection['local_id']?.toString() ??
              'LOCAL-${DateTime.now().millisecondsSinceEpoch}';

      final record =
          Map<String, dynamic>.from(collection);

      record['local_id'] = localId;
      record['sync_status'] = 'pending';
      record['saved_at'] =
          DateTime.now().toIso8601String();

      // -------------------------------------------------------
      // ADD RECORD
      // -------------------------------------------------------

      existing.add(record);

      await prefs.setString(
        _pendingCollectionsKey,
        jsonEncode(existing),
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  // =========================================================
  // GET PENDING COLLECTIONS
  // =========================================================

  static Future<List<Map<String, dynamic>>>
      getPendingCollections() async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final value =
          prefs.getString(
        _pendingCollectionsKey,
      );

      if (value == null ||
          value.trim().isEmpty) {
        return [];
      }

      final decoded =
          jsonDecode(value);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .where(
            (item) => item is Map,
          )
          .map(
            (item) =>
                Map<String, dynamic>.from(
              item as Map,
            ),
          )
          .toList();
    } catch (error) {
      return [];
    }
  }

  // =========================================================
  // GET PENDING COUNT
  // =========================================================

  static Future<int> getPendingCount() async {
    final collections =
        await getPendingCollections();

    return collections.length;
  }

  // =========================================================
  // REMOVE ONE PENDING COLLECTION
  // =========================================================
  //
  // Called after a locally saved collection is successfully
  // uploaded to the backend.
  // =========================================================

  static Future<bool> removePendingCollection(
    String localId,
  ) async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final collections =
          await getPendingCollections();

      collections.removeWhere(
        (item) =>
            item['local_id']?.toString() ==
            localId,
      );

      await prefs.setString(
        _pendingCollectionsKey,
        jsonEncode(collections),
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  // =========================================================
  // REMOVE MULTIPLE PENDING COLLECTIONS
  // =========================================================

  static Future<bool> removePendingCollections(
    List<String> localIds,
  ) async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final collections =
          await getPendingCollections();

      collections.removeWhere(
        (item) {
          final localId =
              item['local_id']
                  ?.toString();

          return localId != null &&
              localIds.contains(localId);
        },
      );

      await prefs.setString(
        _pendingCollectionsKey,
        jsonEncode(collections),
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  // =========================================================
  // UPDATE PENDING COLLECTION
  // =========================================================

  static Future<bool> updatePendingCollection(
    String localId,
    Map<String, dynamic> updatedCollection,
  ) async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      final collections =
          await getPendingCollections();

      final index =
          collections.indexWhere(
        (item) =>
            item['local_id']?.toString() ==
            localId,
      );

      if (index == -1) {
        return false;
      }

      final updated =
          Map<String, dynamic>.from(
        updatedCollection,
      );

      updated['local_id'] =
          localId;

      updated['sync_status'] =
          'pending';

      collections[index] =
          updated;

      await prefs.setString(
        _pendingCollectionsKey,
        jsonEncode(collections),
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  // =========================================================
  // CLEAR ALL PENDING COLLECTIONS
  // =========================================================
  //
  // Useful for testing/resetting local data.
  // =========================================================

  static Future<bool> clearPendingCollections() async {
    try {
      final prefs =
          await SharedPreferences.getInstance();

      await prefs.remove(
        _pendingCollectionsKey,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  // =========================================================
  // CHECK WHETHER LOCAL RECORD EXISTS
  // =========================================================

  static Future<bool> containsLocalId(
    String localId,
  ) async {
    final collections =
        await getPendingCollections();

    return collections.any(
      (item) =>
          item['local_id']?.toString() ==
          localId,
    );
  }
}