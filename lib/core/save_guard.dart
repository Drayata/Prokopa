import 'package:material_ui/material_ui.dart';

/// Menjalankan penyimpanan. Kalau gagal, menampilkan pesan dan mengembalikan
/// false. Penyebabnya sengaja tidak ditampilkan karena bisa memuat isi data.
Future<bool> trySave(BuildContext context, Future<void> Function() save) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await save();
    return true;
  } catch (_) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
      );
    return false;
  }
}
