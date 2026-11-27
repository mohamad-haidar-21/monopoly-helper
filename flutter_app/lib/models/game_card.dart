enum DeckType { chance, community }

class GameCard {
  final int? id;
  final DeckType deck;
  final String text;
  final bool keepable; // e.g. "Get Out of Jail Free"

  GameCard({
    this.id,
    required this.deck,
    required this.text,
    this.keepable = false,
  });

  factory GameCard.fromJson(Map<String, dynamic> json) {
    return GameCard(
      id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
      deck: (json['deck_type'] ?? json['type']) == 'community'
          ? DeckType.community
          : DeckType.chance,
      text: json['text'] as String,
      keepable: json['keepable'] == true || json['keepable'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'deck_type': deck == DeckType.chance ? 'chance' : 'community',
        'text': text,
        'keepable': keepable,
      };
}
