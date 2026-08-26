import 'package:flutter/foundation.dart';
import 'storage_service.dart';

class ProfileImageNotifier extends ValueNotifier<String?> {
  ProfileImageNotifier._() : super(null);

  static final ProfileImageNotifier instance = ProfileImageNotifier._();

  bool _hasLoaded = false;

  bool get hasLoaded => _hasLoaded;

  Future<void> load() async {
    final path = await StorageService.getProfileImagePath();

    value = (path == null || path.trim().isEmpty) ? null : path;
    _hasLoaded = true;
  }

  Future<void> updateImage(String path) async {
    await StorageService.saveProfileImagePath(path);

    value = path;
    _hasLoaded = true;
  }

  Future<void> clearImage() async {
    await StorageService.saveProfileImagePath('');

    value = null;
    _hasLoaded = true;
  }

  void clearMemory() {
    value = null;
    _hasLoaded = false;
  }
}
