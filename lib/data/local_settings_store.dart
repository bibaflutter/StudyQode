import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSettingsStore {
  const LocalSettingsStore();

  static const _themeModeKey = 'app_theme_mode';

  Future<ThemeMode> loadThemeMode() async {
    final preferences = await SharedPreferences.getInstance();
    return switch (preferences.getString(_themeModeKey)) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.light,
    };
  }

  Future<bool> saveThemeMode(ThemeMode mode) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.setString(
      _themeModeKey,
      mode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  Future<String?> loadAvatarPath(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_avatarKey(userId));
  }

  Future<String?> pickAndSaveAvatar(String userId) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
    );
    if (image == null) return null;

    final directory = await getApplicationSupportDirectory();
    final extension = _fileExtension(image.name);
    final userKey = base64Url.encode(utf8.encode(userId.trim().toLowerCase()));
    final destination = File(
      '${directory.path}${Platform.pathSeparator}avatar_${userKey}_${DateTime.now().microsecondsSinceEpoch}$extension',
    );
    await File(image.path).copy(destination.path);

    final preferences = await SharedPreferences.getInstance();
    final key = _avatarKey(userId);
    final previousPath = preferences.getString(key);
    final saved = await preferences.setString(key, destination.path);
    if (!saved) {
      await destination.delete();
      throw StateError('Could not save the selected profile photo.');
    }

    if (previousPath != null) {
      final previousFile = File(previousPath);
      if (await previousFile.exists() &&
          _isInsideDirectory(previousFile.path, directory.path)) {
        await previousFile.delete();
      }
    }
    return destination.path;
  }

  Future<bool> removeAvatar(String userId) async {
    final preferences = await SharedPreferences.getInstance();
    final key = _avatarKey(userId);
    final previousPath = preferences.getString(key);
    final removed = await preferences.remove(key);
    if (!removed) return false;

    if (previousPath != null) {
      final directory = await getApplicationSupportDirectory();
      final previousFile = File(previousPath);
      if (await previousFile.exists() &&
          _isInsideDirectory(previousFile.path, directory.path)) {
        await previousFile.delete();
      }
    }
    return true;
  }

  String _avatarKey(String userId) {
    final encodedUserId = base64Url.encode(
      utf8.encode(userId.trim().toLowerCase()),
    );
    return 'profile_avatar_$encodedUserId';
  }

  String _fileExtension(String fileName) {
    final separator = fileName.lastIndexOf('.');
    if (separator < 0) return '.jpg';
    final extension = fileName.substring(separator).toLowerCase();
    return const {'.jpg', '.jpeg', '.png', '.webp'}.contains(extension)
        ? extension
        : '.jpg';
  }

  bool _isInsideDirectory(String filePath, String directoryPath) {
    final normalizedFilePath = File(filePath).absolute.path.toLowerCase();
    final normalizedDirectoryPath =
        Directory(directoryPath).absolute.path.toLowerCase();
    return normalizedFilePath.startsWith(
      '$normalizedDirectoryPath${Platform.pathSeparator}',
    );
  }
}
