import 'game_models.dart';

/// Concise, player-facing summaries for supported Space Marine detachments.
/// Check official rules for edge cases and updates.
abstract final class DetachmentReference {
  static List<RuleEntry> rulesFor(String name) {
    switch (name) {
      case "Medusa's Wrath":
        return const [
          RuleEntry(
            name: "Medusa's Wrath — detachment rule",
            category: "Medusa's Wrath",
            summary:
                'When an eligible Adeptus Astartes unit shoots or fights, it can re-roll one hit, wound, or damage roll.',
            details:
                'While the unit is within 6 inches of Cannok Var or Iron Father Feirros, it can instead re-roll one of each roll type. Check Iron Hands chapter restrictions.',
          ),
        ];
      case 'Ironclad Champions':
        return const [
          RuleEntry(
            name: 'Enduring Vengeance',
            category: 'Ironclad Champions',
            summary: 'Your Dreadnought units can re-roll Hit rolls of 1.',
            details: 'This is the Ironclad Champions detachment rule.',
          ),
        ];
      default:
        return const [];
    }
  }

  static List<Stratagem> stratagemsFor(String name) {
    switch (name) {
      case "Medusa's Wrath":
        return const [
          Stratagem(
              name: 'Methodical Brutality',
              cp: 1,
              phase: 'Shooting / Fight',
              summary: 'Boost a unit’s attacks.',
              when: 'When an eligible unit shoots or fights.',
              target: 'One friendly Adeptus Astartes unit.',
              effect:
                  'Its attacks gain Sustained Hits 1. If it is a Vehicle, it also gains +1 to wound.'),
          Stratagem(
              name: 'Spirits of Iron',
              cp: 1,
              phase: 'Shooting / Fight',
              summary: 'Protect against mortal wounds.',
              when: 'When an eligible unit is attacked.',
              target: 'One friendly Adeptus Astartes unit.',
              effect:
                  'The unit has Feel No Pain 5+ against mortal wounds for the rest of the phase.'),
          Stratagem(
              name: 'Ancient Fury',
              cp: 1,
              phase: 'Shooting / Fight',
              summary: 'Empower a Dreadnought until your next Command phase.',
              when: 'When an eligible Dreadnought acts or is targeted.',
              target: 'One friendly Dreadnought unit.',
              effect:
                  'Gain +1 to hit and +1 to Toughness, Move, Leadership and Objective Control until your next Command phase.'),
          Stratagem(
              name: 'Unbowed Conviction',
              cp: 1,
              phase: 'Shooting / Fight',
              summary: 'Ignore penalties when damaged.',
              when:
                  'When an eligible unit below Starting Strength shoots or fights.',
              target:
                  'One friendly Adeptus Astartes unit below Starting Strength.',
              effect:
                  'Ignore modifiers to its skills, Hit rolls and Wound rolls until your next Command phase.'),
        ];
      case 'Ironclad Champions':
        return const [
          Stratagem(
              name: 'Adamantine Terror',
              cp: 1,
              phase: 'Fight',
              summary: 'Force Battle-shock tests against engaged enemies.',
              when: 'At the start of either Fight phase.',
              target: 'One friendly Dreadnought unit.',
              effect:
                  'Enemy units engaged with it take a Battle-shock test with a -1 modifier.'),
          Stratagem(
              name: 'Mercy Is Weakness',
              cp: 1,
              phase: 'Shooting / Fight',
              summary: 'Give a Dreadnought Lethal Hits or Sustained Hits 1.',
              when: 'When the Dreadnought is selected to shoot or fight.',
              target: 'One friendly Dreadnought unit.',
              effect:
                  'Choose Lethal Hits or Sustained Hits 1 for the applicable attacks.'),
          Stratagem(
              name: 'Unstoppable Advance',
              cp: 1,
              phase: 'Movement / Charge',
              summary: 'Give a moving or charging Dreadnought Mobile.',
              when: 'When an eligible Dreadnought moves or declares a charge.',
              target: 'One friendly Dreadnought unit.',
              effect:
                  'The unit gains Mobile for the applicable move or charge.'),
        ];
      default:
        return const [];
    }
  }
}
