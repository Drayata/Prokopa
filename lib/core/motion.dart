import 'package:flutter/widgets.dart';

/// Nol kalau pengguna mengurangi animasi, jadi langsung di posisi akhir.
Duration motionDuration(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 200);
