import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RtbLogo extends StatelessWidget {
  final double size;
  final bool showBackground;

  const RtbLogo({super.key, this.size = 120, this.showBackground = false});

  static const String _svgString = '''
<svg viewBox="0 0 200 200" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="goldGrad" x1="0%" y1="0%" x2="100%" y2="100%">
      <stop offset="0%" stop-color="#F3E5AB"/>
      <stop offset="50%" stop-color="#D4AF37"/>
      <stop offset="100%" stop-color="#996515"/>
    </linearGradient>
    <linearGradient id="navyGrad" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#13214A"/>
      <stop offset="100%" stop-color="#070C1D"/>
    </linearGradient>
  </defs>
  <circle cx="100" cy="100" r="92" fill="url(#navyGrad)" stroke="url(#goldGrad)" stroke-width="5"/>
  <circle cx="100" cy="100" r="82" fill="none" stroke="url(#goldGrad)" stroke-width="1" stroke-dasharray="4 4"/>
  <path d="M96 22 H104 V32 H114 V40 H104 V50 H96 V40 H86 V32 H96 Z" fill="url(#goldGrad)"/>
  <path d="M72 68 L84 52 L100 62 L116 52 L128 68 Z" fill="url(#goldGrad)"/>
  <path d="M76 74 H124 L118 90 H82 Z" fill="url(#goldGrad)"/>
  <path d="M84 94 C82 118, 74 132, 68 144 H132 C126 132, 118 118, 116 94 Z" fill="url(#goldGrad)"/>
  <rect x="60" y="148" width="80" height="8" rx="3" fill="url(#goldGrad)"/>
  <rect x="54" y="160" width="92" height="10" rx="4" fill="url(#goldGrad)"/>
  <text x="100" y="132" font-family="Georgia, serif" font-weight="bold" font-size="22" fill="#0A1128" text-anchor="middle" letter-spacing="2">RTB</text>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: showBackground
          ? BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFD4AF37).withOpacity(0.25),
                  blurRadius: 24,
                  spreadRadius: 2,
                ),
              ],
            )
          : null,
      child: SvgPicture.string(_svgString),
    );
  }
}
