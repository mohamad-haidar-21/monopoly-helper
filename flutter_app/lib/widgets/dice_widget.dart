import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/audio_service.dart';

class DiceWidget extends StatefulWidget {
  final void Function(int die1, int die2) onRollComplete;
  const DiceWidget({super.key, required this.onRollComplete});

  @override
  State<DiceWidget> createState() => _DiceWidgetState();
}

class _DiceWidgetState extends State<DiceWidget> {
  int die1 = 1;
  int die2 = 1;
  bool rolling = false;
  final Random _rng = Random();

  Future<void> _roll() async {
    if (rolling) return;
    setState(() => rolling = true);
    await AudioService.playDiceSound();
    const totalTicks = 10;
    for (int i = 0; i < totalTicks; i++) {
      await Future.delayed(const Duration(milliseconds: 60));
      if (!mounted) return;
      setState(() {
        die1 = _rng.nextInt(6) + 1;
        die2 = _rng.nextInt(6) + 1;
      });
    }

    if (!mounted) return;
    setState(() => rolling = false);
    widget.onRollComplete(die1, die2);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Fill all the space the parent gives us (if bounded),
        // so the whole area around the dice is tappable.
        final content = Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _Die(value: die1),
                  const SizedBox(width: 20),
                  _Die(value: die2),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: rolling ? null : _roll,
                icon: const Icon(Icons.casino),
                label: Text(rolling ? 'Rolling...' : 'Roll Dice'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC0392B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (!rolling && (die1 + die2) > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Total: ${die1 + die2}',
                    style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white70),
                  ),
                ),
            ],
          ),
        );

        return GestureDetector(
          behavior: HitTestBehavior.opaque, // empty space is tappable
          onTap: rolling ? null : _roll,
          child: SizedBox(
            width: constraints.hasBoundedWidth ? constraints.maxWidth : null,
            height: constraints.hasBoundedHeight ? constraints.maxHeight : null,
            child: content,
          ),
        );
      },
    );
  }
}
class _Die extends StatelessWidget {
  final int value;
  const _Die({required this.value});

  static const Map<int, List<Alignment>> _pips = {
    1: [Alignment.center],
    2: [Alignment.topLeft, Alignment.bottomRight],
    3: [Alignment.topLeft, Alignment.center, Alignment.bottomRight],
    4: [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight],
    5: [Alignment.topLeft, Alignment.topRight, Alignment.center, Alignment.bottomLeft, Alignment.bottomRight],
    6: [
      Alignment.topLeft,
      Alignment.topRight,
      Alignment.centerLeft,
      Alignment.centerRight,
      Alignment.bottomLeft,
      Alignment.bottomRight,
    ],
  };

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 100),
      width: 70,
      height: 70,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 6, offset: Offset(0, 3))],
      ),
      child: Stack(
        children: (_pips[value] ?? _pips[1]!)
            .map((align) => Align(
                  alignment: align,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(color: Color(0xFF1B1B1B), shape: BoxShape.circle),
                  ),
                ))
            .toList(),
      ),
    );
  }
}
