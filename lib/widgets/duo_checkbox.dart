import 'package:flutter/material.dart';

class DuoCheckbox extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const DuoCheckbox({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: value ? color : Colors.white,
          border: Border.all(color: value ? color : Colors.black12, width: 2),
          boxShadow: value
              ? [
                  BoxShadow(
                      color: color.withOpacity(.35),
                      blurRadius: 10,
                      spreadRadius: 1)
                ]
              : [const BoxShadow(color: Color(0x11000000), blurRadius: 6)],
        ),
        child: value
            ? const Icon(Icons.check, size: 18, color: Colors.white)
            : const SizedBox.shrink(),
      ),
    );
  }
}
