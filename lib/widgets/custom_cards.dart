import 'package:flutter/material.dart';

import '../theme.dart';

Widget smallInfo(String title, String value, IconData icon) => Container(
  padding: const EdgeInsets.all(13),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
  ),
  child: Row(
    children: [
      Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: palePurple,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: purple),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: muted, fontSize: 10)),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ],
  ),
);

Widget statCard(String number, String label, IconData icon) => Container(
  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(15),
  ),
  child: Column(
    children: [
      Icon(icon, color: purple, size: 20),
      const SizedBox(height: 8),
      Text(
        number,
        style: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.bold,
          color: ink,
        ),
      ),
      Text(label, style: const TextStyle(fontSize: 11, color: muted)),
    ],
  ),
);

Widget tip(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.check_circle, size: 17, color: purple),
      const SizedBox(width: 8),
      Expanded(
        child: Text(text, style: const TextStyle(fontSize: 12, color: muted)),
      ),
    ],
  ),
);
