import 'package:flutter/material.dart';

import '../theme.dart';

Widget errorView(String pesan, VoidCallback onRetry) => Center(
  child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.cloud_off, size: 40, color: muted),
        const SizedBox(height: 10),
        Text(pesan, textAlign: TextAlign.center, style: const TextStyle(color: ink)),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Coba lagi')),
      ],
    ),
  ),
);
