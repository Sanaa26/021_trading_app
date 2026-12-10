import 'package:flutter/material.dart';

class UpdateFlash extends StatelessWidget {
  const UpdateFlash({super.key, required this.up});

  final bool up;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: up ? Colors.green.withOpacity(.12) : Colors.red.withOpacity(.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        up ? Icons.arrow_upward : Icons.arrow_downward,
        size: 13,
        color: up ? Colors.green : Colors.red,
      ),
    );
  }
}
