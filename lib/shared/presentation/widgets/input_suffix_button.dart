import 'package:flutter/material.dart';

/// Ação integrada ao campo, mantendo uma área de toque acessível.
class InputSuffixButton extends StatelessWidget {
  const InputSuffixButton(
      {super.key,
      required this.tooltip,
      required this.icon,
      required this.onPressed});
  final String tooltip;
  final Widget icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        icon: icon,
        style: IconButton.styleFrom(
          backgroundColor: Colors.transparent,
          disabledBackgroundColor: Colors.transparent,
          side: BorderSide.none,
          shape: const CircleBorder(),
          minimumSize: const Size(44, 44),
          maximumSize: const Size(44, 44),
        ),
      );
}
