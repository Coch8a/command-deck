class SecondaryObjective {
  const SecondaryObjective({
    required this.id,
    required this.name,
    required this.description,
    required this.points,
    this.timing = 'End of turn',
    this.scoreOptions = const [],
    this.specialRule = '',
  });
  final String id, name, description, timing, specialRule;
  final int points;
  final List<int> scoreOptions;

  factory SecondaryObjective.fromJson(Map<String, dynamic> j) =>
      SecondaryObjective(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String,
        points: (j['points'] as num).toInt(),
        timing: j['timing'] as String? ?? 'End of turn',
        specialRule: j['specialRule'] as String? ?? '',
        scoreOptions: (j['scoreOptions'] as List?)
                ?.map((e) => (e as num).toInt())
                .toList() ??
            [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'points': points,
        'timing': timing,
        'scoreOptions': scoreOptions,
        'specialRule': specialRule,
      };
}

class ResolvedSecondary {
  const ResolvedSecondary(
      {required this.card,
      required this.round,
      required this.awarded,
      required this.completed});
  final SecondaryObjective card;
  final int round;
  final int awarded;
  final bool completed;

  factory ResolvedSecondary.fromJson(Map<String, dynamic> json) =>
      ResolvedSecondary(
        card: SecondaryObjective.fromJson(
            Map<String, dynamic>.from(json['card'] as Map)),
        round: json['round'] as int,
        awarded: json['awarded'] as int,
        completed: json['completed'] as bool,
      );

  Map<String, dynamic> toJson() => {
        'card': card.toJson(),
        'round': round,
        'awarded': awarded,
        'completed': completed
      };
}

class Mission {
  const Mission({
    required this.name,
    required this.deployment,
    required this.description,
    required this.scoring,
    required this.disposition,
    this.opponentDisposition = 'Take and Hold',
    this.scoringTiming = 'Check the mission card',
    this.referenceUrl = '',
  });
  final String name, deployment, description, scoring, disposition;
  final String opponentDisposition, scoringTiming, referenceUrl;

  factory Mission.fromJson(Map<String, dynamic> j) => Mission(
        name: j['name'] as String,
        deployment: j['deployment'] as String? ?? 'Dawn of War',
        description: j['description'] as String,
        scoring: j['scoring'] as String,
        disposition: j['disposition'] as String,
        opponentDisposition:
            j['opponentDisposition'] as String? ?? 'Take and Hold',
        scoringTiming:
            j['scoringTiming'] as String? ?? 'Check the mission card',
        referenceUrl: j['referenceUrl'] as String? ?? '',
      );
}

class RuleEntry {
  const RuleEntry({
    required this.name,
    required this.summary,
    this.category = 'Army Rule',
    this.timing = '',
    this.details = '',
  });

  final String name, summary, category, timing, details;

  factory RuleEntry.fromJson(Map<String, dynamic> j) => RuleEntry(
        name: j['name'] as String,
        summary: j['summary'] as String,
        category: j['category'] as String? ?? 'Army Rule',
        timing: j['timing'] as String? ?? '',
        details: j['details'] as String? ?? '',
      );
}

class Stratagem {
  const Stratagem({
    required this.name,
    required this.cp,
    required this.phase,
    required this.summary,
    this.when = '',
    this.target = '',
    this.effect = '',
  });

  final String name, phase, summary, when, target, effect;
  final int cp;

  factory Stratagem.fromJson(Map<String, dynamic> j) => Stratagem(
        name: j['name'] as String,
        cp: (j['cp'] as num).toInt(),
        phase: j['phase'] as String,
        summary: j['summary'] as String,
        when: j['when'] as String? ?? '',
        target: j['target'] as String? ?? '',
        effect: j['effect'] as String? ?? '',
      );
}
