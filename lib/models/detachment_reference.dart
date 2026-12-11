import 'game_models.dart';

/// Concise, player-facing summaries for supported detachments.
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
      case 'Haloscreed Battle Clade':
        return const [
          RuleEntry(
            name: 'Noospheric Transference',
            category: 'Haloscreed Battle Clade',
            timing: 'Your Command phase',
            summary:
                'Select a small number of Adeptus Mechanicus units to receive Halo Override until your next Command phase.',
            details:
                'The number of units depends on battle size: 1 at Incursion, 2 at Strike Force, and 3 at Onslaught. Then choose one Override for those Halo Override units: +2 inches Move, +1 Toughness, charge after Advancing, or Stealth.',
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
              phase: 'Command',
              summary: 'Empower a Dreadnought until your next Command phase.',
              when: 'Your Command phase.',
              target: 'One friendly Dreadnought unit.',
              effect:
                  'That unit gains +1 to hit and improved battlefield performance until your next Command phase.'),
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
      case 'Haloscreed Battle Clade':
        return const [
          Stratagem(
              name: 'Eradication Protocols',
              cp: 1,
              phase: 'Shooting / Fight',
              summary: 'Improve offensive output against the foe.',
              when: 'Your Shooting phase or the Fight phase.',
              target:
                  'One Adeptus Mechanicus unit that has not been selected to shoot or fight this phase.',
              effect:
                  'Re-roll Wound rolls of 1, and Halo Override units also re-roll Hit rolls of 1 until the end of the phase.'),
          Stratagem(
              name: 'Targeting Override',
              cp: 1,
              phase: 'Shooting / Fight',
              summary: 'Turn accurate fire into critical strikes.',
              when: 'Your Shooting phase or the Fight phase.',
              target:
                  'One Adeptus Mechanicus unit that has not been selected to shoot or fight this phase.',
              effect:
                  'Unmodified Hit rolls of 5+ score Critical Hits until the end of the phase.'),
          Stratagem(
              name: 'Neural Overload',
              cp: 1,
              phase: 'Movement',
              summary: 'Apply an Override ability directly to a unit.',
              when: 'Your Movement phase.',
              target: 'One Adeptus Mechanicus unit.',
              effect:
                  'Choose one Override ability for that unit until your next Command phase. Halo Override units suffer D3 mortal wounds when you do this.'),
          Stratagem(
              name: 'Aggressive Impulse',
              cp: 1,
              phase: 'Movement',
              summary:
                  'A transport surges forward and still enables an assault.',
              when: 'Your Movement phase.',
              target:
                  'One Skorpius Dunerider that has not been selected to move this phase.',
              effect:
                  'Units that disembark from it after it makes a Normal move can still declare a charge this turn.'),
          Stratagem(
              name: 'Guided Retreat',
              cp: 1,
              phase: 'Movement',
              summary: 'Fall back under guidance without losing momentum.',
              when: 'Your Movement phase.',
              target: 'One Adeptus Mechanicus unit.',
              effect:
                  'That unit can shoot and charge in a turn in which it Fell Back; Halo Override units can also re-roll Desperate Escape tests.'),
          Stratagem(
              name: 'Analytical Divination',
              cp: 1,
              phase: 'Movement',
              summary:
                  'Reposition nearby infantry in response to an enemy move.',
              when:
                  'Your opponent’s Movement phase, just after an enemy unit ends a move nearby.',
              target:
                  'One nearby Adeptus Mechanicus Infantry unit, excluding Kataphrons.',
              effect:
                  'Make a Normal move of up to D6 inches, or up to 6 inches instead if the unit has Halo Override.'),
        ];
      default:
        return const [];
    }
  }
}
