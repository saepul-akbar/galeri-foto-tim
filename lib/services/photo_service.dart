import 'dart:async';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/photo.dart';

class PhotoService {
  final SupabaseClient _client = Supabase.instance.client;
  static const String _table = 'photos';
  static const String _bucket = 'photos';

  /// Stream realtime daftar foto (terbaru di atas).
  Stream<List<Photo>> streamPhotos() {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(Photo.fromMap).toList());
  }

  /// Ambil daftar foto sekali (opsional filter berdasarkan judul).
  Future<List<Photo>> getPhotos({String? keyword}) async {
    var query = _client.from(_table).select();

    if (keyword != null && keyword.trim().isNotEmpty) {
      query = query.ilike('title', '%${keyword.trim()}%');
    }

    final List<dynamic> rows = await query.order('created_at', ascending: false);
    return rows
        .map((row) => Photo.fromMap(Map<String, dynamic>.from(row as Map)))
        .toList();
  }

  /// Tambah foto baru: upload gambar ke Storage lalu simpan metadata ke tabel.
  Future<Photo> createPhoto({
    required String title,
    String? description,
    required dynamic image,
  }) async {
    final XFile file = image as XFile;
    final bytes = await file.readAsBytes();
    final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
    final path = 'uploads/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage.from(_bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: 'image/$ext'),
    );

    final imageUrl = _client.storage.from(_bucket).getPublicUrl(path);

    final inserted = await _client
        .from(_table)
        .insert({
      'title': title.trim(),
      'description': description?.trim().isEmpty == true
          ? null
          : description?.trim(),
      'image_url': imageUrl,
      'image_path': path,
    })
        .select()
        .single();

    return Photo.fromMap(Map<String, dynamic>.from(inserted));
  }

  /// Ubah judul/deskripsi, dan ganti gambar jika [newImage] diisi.
  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    dynamic newImage,
  }) async {
    String imageUrl = photo.imageUrl;
    String imagePath = photo.imagePath;

    if (newImage != null) {
      final XFile file = newImage as XFile;
      final bytes = await file.readAsBytes();
      final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
      final newPath = 'uploads/${DateTime.now().millisecondsSinceEpoch}.$ext';

      await _client.storage.from(_bucket).uploadBinary(
        newPath,
        bytes,
        fileOptions: FileOptions(contentType: 'image/$ext'),
      );

      // Hapus gambar lama dari Storage agar tidak menumpuk.
      if (photo.imagePath.isNotEmpty) {
        await _client.storage.from(_bucket).remove([photo.imagePath]);
      }

      imagePath = newPath;
      imageUrl = _client.storage.from(_bucket).getPublicUrl(newPath);
    }

    final updated = await _client
        .from(_table)
        .update({
      'title': title.trim(),
      'description': description?.trim().isEmpty == true
          ? null
          : description?.trim(),
      'image_url': imageUrl,
      'image_path': imagePath,
    })
        .eq('id', photo.id)
        .select()
        .single();

    return Photo.fromMap(Map<String, dynamic>.from(updated));
  }

  /// Hapus data foto dari tabel sekaligus file gambarnya di Storage.
  Future<void> deletePhoto(Photo photo) async {
    if (photo.imagePath.isNotEmpty) {
      await _client.storage.from(_bucket).remove([photo.imagePath]);
    }
    await _client.from(_table).delete().eq('id', photo.id);
  }
}