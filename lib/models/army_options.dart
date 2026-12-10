class DetachmentOption {
  const DetachmentOption(this.name, this.dp, this.disposition);
  final String name;
  final int dp;
  final String disposition;
}

class ArmyOptions {
  static const supportedArmy = 'Space Marines';
  static const supportedDetachment = 'Gladius Task Force';
  static const armies = <String>[
    'Space Marines',
    'Astra Militarum',
    'Adepta Sororitas',
    'Adeptus Custodes',
    'Adeptus Mechanicus',
    'Imperial Knights',
    'Chaos Space Marines',
    'Death Guard',
    'Thousand Sons',
    'World Eaters',
    'Chaos Daemons',
    'Chaos Knights',
    'Aeldari',
    'Drukhari',
    'Orks',
    'Necrons',
    'Tyranids',
    "T'au Empire",
    'Leagues of Votann',
    'Genestealer Cults',
  ];

  static const spaceMarineDetachments = <DetachmentOption>[
    DetachmentOption('Gladius Task Force', 3, 'Priority Assets'),
    DetachmentOption("Medusa's Wrath", 2, 'Purge the Foe'),
    DetachmentOption('Ironclad Champions', 1, 'Priority Assets'),
  ];

  static List<DetachmentOption> optionsFor(String army) =>
      army == supportedArmy ? spaceMarineDetachments : const [];

  static List<String> detachmentsFor(String army) => army == supportedArmy
      ? spaceMarineDetachments.map((d) => d.name).toList()
      : const [''];

  static String initialDetachment(String army) =>
      army == supportedArmy ? supportedDetachment : '';

  static int budgetFor(int gameSize) => gameSize <= 1000 ? 2 : 3;

  static int spentFor(String army, Iterable<String> selected) {
    final names = selected.toSet();
    return optionsFor(army)
        .where((option) => names.contains(option.name))
        .fold(0, (total, option) => total + option.dp);
  }

  static bool isValidSelection(String army, int gameSize, List<String> chosen) {
    if (army != supportedArmy) return chosen.isEmpty;
    if (chosen.isEmpty || chosen.toSet().length != chosen.length) return false;
    final allowed = detachmentsFor(army);
    if (!chosen.every(allowed.contains)) return false;
    if (chosen.length == 1 &&
        chosen.first == supportedDetachment &&
        gameSize <= 1000) {
      // Incursion permits a single 3-DP detachment.
      return true;
    }
    return spentFor(army, chosen) <= budgetFor(gameSize);
  }

  static List<String> sanitize(
      String army, int gameSize, Iterable<String> proposed) {
    if (army != supportedArmy) return <String>[];
    final result = <String>[];
    for (final name in proposed) {
      if (result.contains(name) || !detachmentsFor(army).contains(name)) {
        continue;
      }
      final candidate = [...result, name];
      if (isValidSelection(army, gameSize, candidate)) result.add(name);
    }
    return result;
  }

  static bool hasBundledRules(String army, String detachment) =>
      army == supportedArmy && detachmentsFor(army).contains(detachment);
}
