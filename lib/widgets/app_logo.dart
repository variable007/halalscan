import 'package:flutter/material.dart';

/// Logo HalalScan — bracket + حلال dalam kotak hijau.
///
/// [logo.png] = green square penuh (dipakai launcher / splash).
/// [logo_mark.png] = artwork putih dengan alpha (dipakai di header hijau).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 28, this.markOnly = false});

  final double size;
  final bool markOnly;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      markOnly ? 'assets/images/logo_mark.png' : 'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
    );
  }
}
