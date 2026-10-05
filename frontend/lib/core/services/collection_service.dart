import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'collector_storage_service.dart';

class CollectionService {
  static const String _baseUrl =
      'https://final-year-research-rust.vercel.app';

  static const Duration _timeout = Duration(seconds: 12);

  static const String _cachedFarmersKey = 'cached_collection_farmers';
  static const String _offlineQueueKey = 'offline_collections_queue';

  static bool _isSyncing = false;
  static bool _isRefreshing = false;

  // =========================================================
  // AUTH HEADERS (local only - works offline)
  // =========================================================

  static Future<Map<String, String>?> _getAuthHeaders() async {
    final token = await CollectorStorageService.getToken();

    if (token == null || token.trim().isEmpty) return null;

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // =========================================================
  // GENERIC REQUEST
  // On network failure / timeout returns offline: true
  // =========================================================

  static Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, dynamic> extra = const {},
  }) async {
    try {
      final headers = await _getAuthHeaders();

      if (headers == null) {
        return {
          'success': false,
          'message': 'Collector session not found. Please login again.',
          ...extra,
        };
      }

      final uri = Uri.parse('$_baseUrl$path');

      final response = method == 'POST'
          ? await http
              .post(uri, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(_timeout)
          : await http.get(uri, headers: headers).timeout(_timeout);

      debugPrint('$method $path -> ${response.statusCode}');

      try {
        final decoded = jsonDecode(response.body);
        final map = Map<String, dynamic>.from(decoded as Map);
        map['status_code'] = response.statusCode;
        return map;
      } catch (_) {
        return {
          'success': false,
          'message':
              'Invalid server response. Status: ${response.statusCode}',
          'status_code': response.statusCode,
          ...extra,
        };
      }
    } catch (error) {
      debugPrint('$method $path network error: $error');

      return {
        'success': false,
        'offline': true,
        'message': 'Unable to connect to the server.',
        ...extra,
      };
    }
  }

  // =========================================================
  // API CALLS
  // =========================================================

  static Future<Map<String, dynamic>> getActiveFarmers() {
    return _request('GET', '/api/collections/farmers',
        extra: {'farmers': []});
  }

  static Future<Map<String, dynamic>> findFarmer({
    required String farmerId,
  }) {
    final clean = farmerId.trim().toUpperCase();

    if (clean.isEmpty) {
      return Future.value({
        'success': false,
        'message': 'Farmer ID is required',
      });
    }

    return _request('GET', '/api/collections/farmers/$clean');
  }

  static Future<Map<String, dynamic>> createCollection({
    required String farmerId,
    required String collectionDate,
    required double grossWeight,
    required int bagCount,
    required double otherDeduction,
  }) {
    return _request(
      'POST',
      '/api/collections',
      body: {
        'farmer_id': farmerId.trim().toUpperCase(),
        'collection_date': collectionDate,
        'gross_weight': grossWeight,
        'bag_count': bagCount,
        'other_deduction': otherDeduction,
      },
    );
  }

  static Future<Map<String, dynamic>> getMyCollections() {
    return _request('GET', '/api/collections/my',
        extra: {'collections': []});
  }

  // =========================================================
  // FARMER CACHE (for offline farmer lookup)
  // =========================================================

  /// Call this after login / on the home screen while online.
  static Future<bool> refreshFarmerCache() async {
    if (_isRefreshing) return false;

    _isRefreshing = true;

    try {
      final result = await getActiveFarmers();

      if (result['success'] != true || result['farmers'] is! List) {
        debugPrint('REFRESH FARMERS FAILED: ${result['message']}');
        return false;
      }

      final Map<String, dynamic> cache = {};

      for (final item in result['farmers'] as List) {
        if (item is! Map) continue;

        final farmer = Map<String, dynamic>.from(item);

        final id =
            farmer['farmer_id']?.toString().trim().toUpperCase() ?? '';
        final name = farmer['full_name']?.toString().trim() ?? '';

        if (id.isEmpty || name.isEmpty) continue;

        cache[id] = {
          'id': farmer['id'],
          'farmer_id': id,
          'full_name': name,
          'district': farmer['district']?.toString().trim() ?? '',
          'nic_number': farmer['nic_number'],
          'phone_number': farmer['phone_number'],
          'status': farmer['status'],
          'route_id': farmer['route_id'],
          'cached_at': DateTime.now().toIso8601String(),
        };
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedFarmersKey, jsonEncode(cache));

      debugPrint('FARMER CACHE UPDATED: ${cache.length} farmers');
      return true;
    } catch (error) {
      debugPrint('REFRESH FARMER CACHE ERROR: $error');
      return false;
    } finally {
      _isRefreshing = false;
    }
  }

  static Future<Map<String, dynamic>> _readFarmerCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cachedFarmersKey);

      if (raw == null || raw.isEmpty) return {};

      final decoded = jsonDecode(raw);

      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (error) {
      debugPrint('READ FARMER CACHE ERROR: $error');
    }

    return {};
  }

  static Future<void> cacheFarmer({
    required String farmerId,
    required String farmerName,
    required String district,
  }) async {
    try {
      final id = farmerId.trim().toUpperCase();
      final farmers = await _readFarmerCache();

      farmers[id] = {
        ...(farmers[id] is Map
            ? Map<String, dynamic>.from(farmers[id])
            : <String, dynamic>{}),
        'farmer_id': id,
        'full_name': farmerName,
        'district': district,
        'status': 'active',
        'cached_at': DateTime.now().toIso8601String(),
      };

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cachedFarmersKey, jsonEncode(farmers));
    } catch (error) {
      debugPrint('CACHE FARMER ERROR: $error');
    }
  }

  static Future<Map<String, dynamic>?> getCachedFarmer(
    String farmerId,
  ) async {
    final farmers = await _readFarmerCache();
    final farmer = farmers[farmerId.trim().toUpperCase()];

    if (farmer is Map) return Map<String, dynamic>.from(farmer);

    return null;
  }

  // =========================================================
  // OFFLINE QUEUE
  // =========================================================

  static Future<List<Map<String, dynamic>>> getOfflineQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();

      final raw = prefs.getString(_offlineQueueKey);

      if (raw == null || raw.isEmpty) return [];

      final decoded = jsonDecode(raw);

      if (decoded is! List) return [];

      return decoded
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (error) {
      debugPrint('GET OFFLINE QUEUE ERROR: $error');
      return [];
    }
  }

  static Future<void> _writeQueue(
    List<Map<String, dynamic>> queue,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    if (queue.isEmpty) {
      await prefs.remove(_offlineQueueKey);
    } else {
      await prefs.setString(_offlineQueueKey, jsonEncode(queue));
    }
  }

  static Future<void> addToOfflineQueue(
    Map<String, dynamic> collection,
  ) async {
    final queue = await getOfflineQueue();
    queue.add(collection);
    await _writeQueue(queue);
  }

  static Future<void> removeFromOfflineQueue(
    Set<String> localIds,
  ) async {
    if (localIds.isEmpty) return;

    // Re-read so items added during the sync are NOT lost.
    final queue = await getOfflineQueue();

    queue.removeWhere(
      (item) => localIds.contains(item['local_id']?.toString()),
    );

    await _writeQueue(queue);
  }

  // =========================================================
  // SYNC OFFLINE QUEUE  (POST /api/collections/sync)
  //
  // Returns:
  //   success, offline, message, status_code,
  //   synced_count, failed_count, pending_count
  // =========================================================

  static Future<Map<String, dynamic>> syncOfflineQueue() async {
    if (_isSyncing) {
      return {
        'success': false,
        'busy': true,
        'message': 'Sync already in progress.',
      };
    }

    _isSyncing = true;

    try {
      final queue = await getOfflineQueue();

      if (queue.isEmpty) {
        return {
          'success': true,
          'synced_count': 0,
          'failed_count': 0,
          'pending_count': 0,
        };
      }

      final payload = queue
          .map(
            (e) => {
              'local_id': e['local_id'],
              'farmer_id': e['farmer_id'],
              'collection_date': e['collection_date'],
              'gross_weight': e['gross_weight'],
              'bag_count': e['bag_count'],
              // server expects deduction PER BAG here
              'bag_deduction': 1,
              'other_deduction': e['other_deduction'],
              'rate': e['rate'],
            },
          )
          .toList();

      final result = await _request(
        'POST',
        '/api/collections/sync',
        body: {'collections': payload},
      );

      if (result['success'] == true) {
        final synced = result['synced'];
        final ids = <String>{};

        if (synced is List) {
          for (final item in synced) {
            if (item is Map && item['local_id'] != null) {
              ids.add(item['local_id'].toString());
            }
          }
        }

        await removeFromOfflineQueue(ids);

        result['synced_count'] = ids.length;
        result['failed_count'] =
            (result['failed'] is List) ? (result['failed'] as List).length : 0;
      }

      result['pending_count'] = (await getOfflineQueue()).length;

      return result;
    } finally {
      _isSyncing = false;
    }
  }
}