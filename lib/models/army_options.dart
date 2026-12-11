class DetachmentOption {
  const DetachmentOption(this.name, this.dp, this.disposition);
  final String name;
  final int dp;
  final String disposition;
}

class ArmyOptions {
  static const primaryArmy = 'Space Marines';
  static const primaryDetachment = 'Gladius Task Force';
  static const supportedArmy = primaryArmy;
  static const supportedDetachment = primaryDetachment;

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

  static const adeptusMechanicusDetachments = <DetachmentOption>[
    DetachmentOption('Haloscreed Battle Clade', 3, 'Priority Assets'),
  ];

  static const Map<String, List<DetachmentOption>> _detachmentMap = {
    'Space Marines': spaceMarineDetachments,
    'Adeptus Mechanicus': adeptusMechanicusDetachments,
  };

  static List<DetachmentOption> optionsFor(String army) =>
      _detachmentMap[army] ?? const [];

  static List<String> detachmentsFor(String army) {
    final options = optionsFor(army);
    // Compatibility with the original blank placeholder for unsupported armies.
    return options.isEmpty ? const [''] : options.map((d) => d.name).toList();
  }

  static String initialDetachment(String army) {
    final options = optionsFor(army);
    return options.isEmpty ? '' : options.first.name;
  }

  static int budgetFor(int gameSize) => gameSize <= 1000 ? 2 : 3;

  static int spentFor(String army, Iterable<String> selected) {
    final names = selected.toSet();
    return optionsFor(army)
        .where((option) => names.contains(option.name))
        .fold(0, (total, option) => total + option.dp);
  }

  static bool _incursionSingleThreeDpException(
      String army, int gameSize, List<String> chosen) {
    if (gameSize > 1000 || chosen.length != 1) return false;
    final options = optionsFor(army);
    final match = options.where((option) => option.name == chosen.first);
    return match.isNotEmpty && match.first.dp == 3;
  }

  static bool isValidSelection(String army, int gameSize, List<String> chosen) {
    final allowed = detachmentsFor(army);
    if (allowed.isEmpty) return chosen.isEmpty;
    if (chosen.isEmpty || chosen.toSet().length != chosen.length) return false;
    if (!chosen.every(allowed.contains)) return false;
    if (_incursionSingleThreeDpException(army, gameSize, chosen)) return true;
    return spentFor(army, chosen) <= budgetFor(gameSize);
  }

  static List<String> sanitize(
      String army, int gameSize, Iterable<String> proposed) {
    final allowed = detachmentsFor(army);
    if (allowed.isEmpty) return <String>[];
    final result = <String>[];
    for (final name in proposed) {
      if (result.contains(name) || !allowed.contains(name)) {
        continue;
      }
      final candidate = [...result, name];
      if (isValidSelection(army, gameSize, candidate)) {
        result.add(name);
      }
    }
    return result;
  }

  static bool hasBundledRules(String army, String detachment) =>
      detachment.isNotEmpty &&
      optionsFor(army).any((option) => option.name == detachment);
}
