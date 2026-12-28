import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import 'backup_format.dart';

/// Pemilih lokasi dan file milik Android. Diganti saat pengujian.
class BackupFiles {
  const BackupFiles();

  /// Backup sungguhan jauh di bawah ini. Mencegah file besar yang salah pilih
  /// menghabiskan memori.
  static const _maxBytes = 50 * 1024 * 1024;

  /// False kalau pengguna membatalkan.
  Future<bool> save(String fileName, Uint8List bytes) async =>
      await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      ) !=
      null;

  /// Null kalau pengguna membatalkan. Semua jenis file ditampilkan karena
  /// sebagian HP tidak mengenali `.json`.
  Future<Uint8List?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    try {
      if ((await file.length() ?? 0) > _maxBytes) {
        throw BackupException.unknownFile;
      }
      return await file.readAsBytes();
    } finally {
      // Pemilih file menyalin backup ke cache, padahal isinya jurnal.
      await FilePicker.clearTemporaryFiles();
    }
  }
}
