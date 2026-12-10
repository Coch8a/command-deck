/// Army names available for setup. Only Space Marines currently has bundled rules.
/// Detachments can be added as more reference datasets become available.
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

  static List<String> detachmentsFor(String army) =>
      army == supportedArmy ? const [supportedDetachment] : const [''];

  static String initialDetachment(String army) => detachmentsFor(army).first;

  static bool hasBundledRules(String army, String detachment) =>
      army == supportedArmy && detachment == supportedDetachment;
}
