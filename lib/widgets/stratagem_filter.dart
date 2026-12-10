import '../models/game_models.dart';

/// Pure filter used by the stratagem screen and unit tests.
List<Stratagem> filterStratagems(
  List<Stratagem> entries, {
  String search = '',
  String phase = 'All',
  int? cp,
}) {
  final term = search.trim().toLowerCase();
  return entries.where((entry) {
    final matchesText = term.isEmpty ||
        [
          entry.name,
          entry.phase,
          entry.summary,
          entry.when,
          entry.target,
          entry.effect
        ].join(' ').toLowerCase().contains(term);
    final matchesPhase = phase == 'All' ||
        entry.phase.split('/').map((e) => e.trim()).contains(phase);
    final matchesCost = cp == null || entry.cp == cp;
    return matchesText && matchesPhase && matchesCost;
  }).toList();
}
