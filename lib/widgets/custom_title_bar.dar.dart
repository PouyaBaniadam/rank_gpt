import 'package:flutter/material.dart';
import 'package:bitsdojo_window/bitsdojo_window.dart';

class MacTitleBar extends StatelessWidget {
  const MacTitleBar({super.key});

  @override
  Widget build(BuildContext context) {
    return WindowTitleBarBox(
      child: Container(
        color: const Color(0xFF1E1E2E),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  _MacButton(
                    color: const Color(0xFFFF5F56),
                    onTap: () => appWindow.close(),
                    icon: Icons.close,
                  ),
                  const SizedBox(width: 8),
                  _MacButton(
                    color: const Color(0xFFFFBD2E),
                    onTap: () => appWindow.minimize(),
                    icon: Icons.remove,
                  ),
                  const SizedBox(width: 8),
                  _MacButton(
                    color: const Color(0xFF27C93F),
                    onTap: () => appWindow.maximizeOrRestore(),
                    icon: Icons.crop_square,
                  ),
                ],
              ),
            ),
            Expanded(
              child: MoveWindow(
                child: const Center(
                  child: Text(
                    'RankGPT',
                    style: TextStyle(color: Colors.white60, fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MacButton extends StatefulWidget {
  final Color color;
  final VoidCallback onTap;
  final IconData icon;

  const _MacButton({
    required this.color,
    required this.onTap,
    required this.icon,
  });

  @override
  State<_MacButton> createState() => _MacButtonState();
}

class _MacButtonState extends State<_MacButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          width: 13,
          height: 13,
          decoration: BoxDecoration(
            color: widget.color,
            shape: BoxShape.circle,
          ),
          child: _isHovered ? Icon(widget.icon, size: 9, color: Colors.black54) : null,
        ),
      ),
    );
  }
}
