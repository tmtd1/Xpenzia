import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Photos are private to this installation and separated by Firebase user ID.
class ProfileImageService {
  static final changes = ValueNotifier<int>(0);
  static Future<Directory> _directory(String uid) async {
    final root = await getApplicationSupportDirectory();
    final key = base64Url.encode(utf8.encode(uid));
    return Directory('${root.path}/profile_photos/$key');
  }

  static Future<File?> load(String uid) async {
    final dir = await _directory(uid);
    final file = File('${dir.path}/photo');
    return await file.exists() ? file : null;
  }

  static Future<XFile?> pick(ImageSource source) => ImagePicker().pickImage(
    source: source, maxWidth: 768, maxHeight: 768, imageQuality: 85,
  );

  static Future<void> save(String uid, XFile photo) async {
    final dir = await _directory(uid);
    await dir.create(recursive: true);
    final temporary = File('${dir.path}/photo.tmp');
    await temporary.writeAsBytes(await photo.readAsBytes(), flush: true);
    final saved = await temporary.rename('${dir.path}/photo');
    await FileImage(saved).evict();
    changes.value++; 
  }

  static Future<void> remove(String uid) async {
    final file = await load(uid);
    if (file != null) {
      await file.delete();
      await FileImage(file).evict();
    }
    changes.value++;
  }
}
