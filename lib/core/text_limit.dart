import 'package:flutter/services.dart';

/// Menolak ketikan yang melewati [max] kode Unicode, sama seperti cara database
/// menghitung panjang.
TextInputFormatter limitRunes(int max) => TextInputFormatter.withFunction(
  (before, after) => after.text.runes.length > max ? before : after,
);
