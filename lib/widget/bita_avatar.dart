// lib/widget/bita_avatar.dart

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class BitaAvatar extends StatefulWidget {
  final double size;
  const BitaAvatar({super.key, this.size = 90});

  @override
  State<BitaAvatar> createState() => _BitaAvatarState();
}

class _BitaAvatarState extends State<BitaAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 2))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.3, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: BitaTheme.purple.withOpacity(0.85), width: 1.5),
          gradient: BitaTheme.avatarOrb,
          boxShadow: [
            BoxShadow(
              color: BitaTheme.purple.withOpacity(_anim.value * 0.55),
              blurRadius: 24,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: widget.size * 0.18,
            height: widget.size * 0.18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFFD070FF),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFB040E0).withOpacity(_anim.value),
                  blurRadius: 10,
                  spreadRadius: 3,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
