import 'package:flutter/material.dart';

import '../theme.dart';

InputDecoration inputDecoration(String label, IconData icon) => InputDecoration(
  hintText: label,
  hintStyle: const TextStyle(color: muted, fontSize: 13),
  prefixIcon: Icon(icon, size: 19, color: muted),
  filled: true,
  fillColor: const Color(0xFFF8F8FB),
  contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: BorderSide.none,
  ),
);

/// [onPressed] boleh null -> tombol nonaktif.
Widget primaryButton(String label, VoidCallback? onPressed, {IconData? icon}) {
  return SizedBox(
    width: double.infinity,
    height: 48,
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      style: FilledButton.styleFrom(
        backgroundColor: purple,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0x806254F5),
        disabledForegroundColor: Colors.white70,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
  );
}

Widget sectionTitle(String title, String action, {VoidCallback? onTap}) => Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 15,
        color: ink,
      ),
    ),
    if (onTap != null)
      TextButton(
        onPressed: onTap,
        child: Text(
          action,
          style: const TextStyle(fontSize: 11, color: purple),
        ),
      )
    else
      Text(action, style: const TextStyle(fontSize: 11, color: muted)),
  ],
);
