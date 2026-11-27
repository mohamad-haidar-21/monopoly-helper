import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../widgets/dice_widget.dart';
import '../services/audio_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isShowingCard = false;

// =========================
// CHANCE CARD
// =========================

  Future<void> _showChanceCard() async {
    if (_isShowingCard) return;

    setState(() {
      _isShowingCard = true;
    });

    final card = await DatabaseHelper.instance.getRandomChanceCard();

    if (!mounted) return;

    setState(() {
      _isShowingCard = false;
    });

    if (card == null) {
      _showNoCardsDialog('النصيب');
      return;
    }
    await AudioService.playCardSound();

    _showCardDialog(
      title: 'النصيب',
      icon: Icons.auto_awesome,
      cardText: card['text'].toString(),
      cardColor: const Color(0xFF2980B9),
    );
  }

// =========================
// CHEST CARD
// =========================

  Future<void> _showChestCard() async {
    if (_isShowingCard) return;

    setState(() {
      _isShowingCard = true;
    });

    final card = await DatabaseHelper.instance.getRandomChestCard();

    if (!mounted) return;

    setState(() {
      _isShowingCard = false;
    });

    if (card == null) {
      _showNoCardsDialog('الصندوق');
      return;
    }
    await AudioService.playCardSound();


    _showCardDialog(
      title: 'الصندوق',
      icon: Icons.inventory_2,
      cardText: card['text'].toString(),
      cardColor: const Color(0xFF12F3B7),
    );
  }

// =========================
// CARD DIALOG
// =========================

  void _showCardDialog({
    required String title,
    required IconData icon,
    required String cardText,
    required Color cardColor,
  }) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 25),
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(
                color: cardColor,
                width: 3,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 45,
                  color: cardColor,
                ),

                const SizedBox(height: 12),

                Text(
                  title,
                  style: TextStyle(
                    color: cardColor,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                // =========================
                // CARD
                // =========================

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black38,
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    cardText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: cardColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'إغلاق',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

// =========================
// NO CARDS DIALOG
// =========================

  void _showNoCardsDialog(String deckName) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('لا توجد بطاقات'),
          content: Text(
            'تم استخدام جميع بطاقات $deckName.',
          ),
          actions: [
            TextButton(
              onPressed: () async {
                if (deckName == 'النصيب') {
                  await DatabaseHelper.instance.resetChanceCards();
                } else {
                  await DatabaseHelper.instance.resetChestCards();
                }

                if (context.mounted) {
                  Navigator.pop(context);
                }
              },
              child: const Text('إعادة البطاقات'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('إغلاق'),
            ),
          ],
        );
      },
    );
  }

// =========================
// BUILD
// =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF151515),
      appBar: AppBar(
        title: const Text(
          'Monopoly Helper',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E1E1E),
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
// =========================
// CHANCE
// =========================

            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _showChanceCard,
                  child: Container(
                    width: 190,
                    height: 90,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2980B9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'النصيب',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

// =========================
// DICE
// =========================

            Expanded(
              flex: 2,
              child: Center(
                child: DiceWidget(
                  onRollComplete: (die1, die2) {
                    debugPrint(
                      'Dice: $die1 + $die2 = ${die1 + die2}',
                    );
                  },
                ),
              ),
            ),

// =========================
// CHEST
// =========================

            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _showChestCard,
                  child: Container(
                    width: 190,
                    height: 90,
                    decoration: BoxDecoration(
                      color: const Color(0xFF12F3CA),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black45,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Text(
                        'الصندوق',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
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
