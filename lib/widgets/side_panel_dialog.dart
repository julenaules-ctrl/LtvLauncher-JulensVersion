import 'package:flauncher/liquid/cristal_prefs.dart';
import 'package:flauncher/liquid/liquid_glass.dart';
import 'package:flauncher/actions.dart';
import 'package:flutter/material.dart';

class SidePanelDialog extends StatelessWidget {
  final Widget child;
  final double width;
  final bool isRightSide;

  const SidePanelDialog({
    required this.child,
    this.width = 250,
    this.isRightSide = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.horizontal(
      right: isRightSide ? Radius.zero : const Radius.circular(24),
      left: isRightSide ? const Radius.circular(24) : Radius.zero,
    );

    return ListenableBuilder(
      listenable: CristalPrefs.instance,
      builder: (context, panel) =>
          Padding(padding: CristalPrefs.instance.insets(MediaQuery.sizeOf(context)), child: panel),
      child: Align(
      alignment: isRightSide ? Alignment.centerRight : Alignment.centerLeft,
      child: Material(
        color: Colors.transparent,
        elevation: 24,
        shadowColor: Colors.black,
        borderRadius: borderRadius,
        child: LiquidGlass(
          radius: 24,
          frost: 1,
          child: Container(
          width: width,
          decoration: BoxDecoration(
            color: const Color(0x99000000),
            borderRadius: borderRadius,
            border: Border.all(
              color: Colors.white.withOpacity(0.08),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Actions(
            actions: { BackIntent: BackAction(context) },
            child: child,
          ),
          ),
        ),
      ),
      ),
    );
  }
}
