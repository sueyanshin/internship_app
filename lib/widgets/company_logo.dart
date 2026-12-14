import 'package:flutter/material.dart';

class CompanyLogo extends StatelessWidget {
  final String? logoUrl;
  final double size;

  const CompanyLogo({super.key, this.logoUrl, this.size = 50});

  @override
  Widget build(BuildContext context) {
    final hasValidUrl = logoUrl != null && logoUrl!.trim().isNotEmpty;

    if (!hasValidUrl) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: const Color(0xFFEEF3FF),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          Icons.business_rounded,
          color: const Color(0xFF2B62F6),
          size: size * 0.55,
        ),
      );
    }

    final isNetwork = logoUrl!.startsWith('http');
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: isNetwork
          ? Image.network(
              logoUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => CompanyLogo(size: size),
            )
          : Image.asset(logoUrl!, width: size, height: size, fit: BoxFit.cover),
    );
  }
}
