import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_models.dart';
import '../models/army_options.dart';
import '../services/data_service.dart';

class GameProvider extends ChangeNotifier {
  DataCatalog? catalog;
  bool loading = true;
  String? loadError;
  bool darkTheme = false;
  int defaultGameSize = 2000;
  String defaultArmy = ArmyOptions.primaryArmy;
  String defaultDetachment = ArmyOptions.primaryDetachment;
  List<String> defaultDetachments = [ArmyOptions.primaryDetachment];
  bool showInchMeasurements = true;
  String remoteDataUrl = '';
  DateTime? lastDataRefresh;
  String get dataSourceSummary {
    final data = catalog;
    if (data == null) return 'Data unavailable';
    if (remoteDataUrl.isEmpty) return 'Bundled data (no HTTPS URL configured)';
    if (data.onlineCount == 4) return 'Online: all 4 files retrieved';
    if (data.onlineCount == 3) {
      return 'Online: 3 core files; Adeptus Mechanicus unavailable';
    }
    if (data.onlineCount == 0) {
      return 'Offline fallback: 3 bundled files; Adeptus Mechanicus unavailable';
    }
    return 'Mixed: ${data.onlineCount} online, ${data.bundledCount} bundled; '
        'Adeptus Mechanicus: ${data.sources['adeptus_mechanicus.json'] ?? 'unavailable'}';
  }

  bool hasGame = false;
  String army = 'Space Marines';
  String detachment = 'Gladius Task Force';
  List<String> detachments = [ArmyOptions.primaryDetachment];
  String mission = 'Battlefield Dominance';
  String deployment = 'Dawn of War';
  String disposition = 'Take and Hold';
  String opponentDisposition = 'Take and Hold';
  int gameSize = 2000;
  int round = 1;
  int cp = 0;
  int bonus =
      0; // Optional non-mission points (e.g. Battle Ready), manually entered.
  final List<int> primary = List.filled(5, 0);
  final List<int> secondary = List.filled(5, 0);
  List<SecondaryObjective> remaining = [];
  List<SecondaryObjective> active = [];
  List<ResolvedSecondary> resolved = [];
  // Two new cards each Command phase, regardless of retained cards.
  int drawsUsed = 0;
  final List<int> drawsByRound = List.filled(5, 0);
  final Set<int> cpDiscardedRounds = {};
  bool redrawUsed = false;
  bool endTurnCpClaimed = false;
  String phase = 'command'; // command, playing, end
  String? _undoState;
  SharedPreferences? _prefs;

  int get primaryTotal => primary.fold(0, (a, b) => a + b);
  int get secondaryTotal => secondary.fold(0, (a, b) => a + b);
  int get total => primaryTotal + secondaryTotal + bonus;
  Mission? get selectedMission {
    for (final m in catalog?.missions ?? <Mission>[]) {
      if (m.name == mission) return m;
    }
    return null;
  }

  Future<void> initialize() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      darkTheme = _prefs?.getBool('darkTheme') ?? false;
      defaultGameSize = _prefs?.getInt('defaultGameSize') ?? 2000;
      final savedArmy = _prefs?.getString('defaultArmy');
      defaultArmy = ArmyOptions.armies.contains(savedArmy)
          ? savedArmy!
          : ArmyOptions.primaryArmy;
      final savedDetachment = _prefs?.getString('defaultDetachment');
      defaultDetachment =
          ArmyOptions.detachmentsFor(defaultArmy).contains(savedDetachment)
              ? savedDetachment!
              : ArmyOptions.initialDetachment(defaultArmy);
      final savedDefaults = _prefs?.getStringList('defaultDetachments');
      defaultDetachments = ArmyOptions.sanitize(
        defaultArmy,
        defaultGameSize,
        savedDefaults ?? [defaultDetachment],
      );
      if (ArmyOptions.optionsFor(defaultArmy).isNotEmpty &&
          defaultDetachments.isEmpty) {
        defaultDetachments = [ArmyOptions.initialDetachment(defaultArmy)];
      }
      defaultDetachment =
          defaultDetachments.isEmpty ? '' : defaultDetachments.first;
      showInchMeasurements = _prefs?.getBool('showInchMeasurements') ?? true;
      remoteDataUrl = _prefs?.getString('remoteDataUrl') ?? '';
      catalog = await DataCatalog.load(baseUrl: remoteDataUrl);
      lastDataRefresh = DateTime.now();
      final saved = _prefs?.getString('currentGame');
      if (saved != null) {
        _restore(Map<String, dynamic>.from(jsonDecode(saved) as Map));
      }
    } catch (e) {
      loadError = 'Unable to load game data: $e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> reloadData() async {
    loading = true;
    loadError = null;
    notifyListeners();
    try {
      catalog = await DataCatalog.load(baseUrl: remoteDataUrl);
      lastDataRefresh = DateTime.now();
    } catch (e) {
      loadError = '$e';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> updateSettings({
    required bool dark,
    required int size,
    required String url,
    String? army,
    String? detachment,
    List<String>? detachments,
    bool? inches,
  }) async {
    darkTheme = dark;
    defaultGameSize = size;
    remoteDataUrl = url.trim();
    if (army != null && ArmyOptions.armies.contains(army)) {
      defaultArmy = army;
      final requested = detachments ??
          [
            if (detachment != null) detachment else ...defaultDetachments,
          ];
      defaultDetachments = ArmyOptions.sanitize(army, size, requested);
      if (ArmyOptions.optionsFor(army).isNotEmpty &&
          defaultDetachments.isEmpty) {
        defaultDetachments = [ArmyOptions.initialDetachment(army)];
      }
      defaultDetachment =
          defaultDetachments.isEmpty ? '' : defaultDetachments.first;
    }
    if (inches != null) showInchMeasurements = inches;
    notifyListeners();
    final prefs = _prefs;
    if (prefs != null) {
      await Future.wait([
        prefs.setBool('darkTheme', darkTheme),
        prefs.setInt('defaultGameSize', defaultGameSize),
        prefs.setString('defaultArmy', defaultArmy),
        prefs.setString('defaultDetachment', defaultDetachment),
        prefs.setStringList('defaultDetachments', defaultDetachments),
        prefs.setBool('showInchMeasurements', showInchMeasurements),
        prefs.setString('remoteDataUrl', remoteDataUrl),
      ]);
    }
  }

  Future<void> setShowInchMeasurements(bool value) async {
    showInchMeasurements = value;
    notifyListeners();
    await _prefs?.setBool('showInchMeasurements', value);
  }

  void startGame(
      {required String selectedMission,
      required int selectedSize,
      String? selectedDeployment,
      String? selectedDisposition,
      String? selectedOpponentDisposition,
      String? selectedArmy,
      String? selectedDetachment,
      List<String>? selectedDetachments}) {
    final list = catalog?.secondaries ?? [];
    mission = selectedMission;
    final match =
        (catalog?.missions ?? []).where((m) => m.name == selectedMission);
    final selected = match.isNotEmpty ? match.first : null;
    deployment = selectedDeployment ?? selected?.deployment ?? 'Dawn of War';
    disposition =
        selectedDisposition ?? selected?.disposition ?? 'Take and Hold';
    opponentDisposition = selectedOpponentDisposition ??
        selected?.opponentDisposition ??
        'Take and Hold';
    army =
        ArmyOptions.armies.contains(selectedArmy) ? selectedArmy! : defaultArmy;
    final requested = selectedDetachments ??
        [
          if (selectedDetachment != null)
            selectedDetachment
          else
            ...defaultDetachments,
        ];
    detachments = ArmyOptions.sanitize(army, selectedSize, requested);
    if (ArmyOptions.optionsFor(army).isNotEmpty && detachments.isEmpty) {
      detachments = [ArmyOptions.initialDetachment(army)];
    }
    detachment = detachments.isEmpty ? '' : detachments.first;
    gameSize = selectedSize;
    hasGame = true;
    round = 1;
    cp = 0;
    bonus = 0;
    for (var i = 0; i < 5; i++) {
      primary[i] = 0;
      secondary[i] = 0;
    }
    remaining = List.of(list)..shuffle(Random());
    active = [];
    resolved = [];
    drawsUsed = 0;
    for (var i = 0; i < 5; i++) {
      drawsByRound[i] = 0;
    }
    cpDiscardedRounds.clear();
    redrawUsed = false;
    endTurnCpClaimed = false;
    phase = 'command';
    _undoState = null;
    _changed();
  }

  void changeRound(int next) {
    if (next < 1 || next > 5) return;
    round = next;
    // A round change resets the Command-phase drawing allowance.
    drawsUsed = drawsByRound[next - 1];
    endTurnCpClaimed = cpDiscardedRounds.contains(next);
    phase = 'command';
    _changed();
  }

  void changeCp(int next) {
    cp = max(0, next);
    _changed();
  }

  void changeBonus(int next) {
    bonus = next.clamp(0, 10).toInt();
    _changed();
  }

  // Applied to a single round; never exceed both per-round and per-game caps.
  void setPrimary(int roundIndex, int value) {
    if (roundIndex < 0 || roundIndex > 4) return;
    final otherTotal = primaryTotal - primary[roundIndex];
    primary[roundIndex] = value.clamp(0, min(15, 45 - otherTotal)).toInt();
    _changed();
  }

  // VP awarded by completed cards cannot be removed by manual adjustments.
  int lockedSecondaryPoints(int roundIndex) {
    return resolved
        .where((card) => card.completed && card.round == roundIndex + 1)
        .fold<int>(0, (sum, card) => sum + card.awarded);
  }

  // Keep secondary scoring consistent with completed-card history.
  // Manual corrections change a single round's score, not the card history.
  // These are useful for adjustments or mission-specific scoring cases.
  void setSecondary(int roundIndex, int value) {
    if (roundIndex < 0 || roundIndex > 4) return;
    final awardedFromCards = lockedSecondaryPoints(roundIndex);
    final otherTotal = secondaryTotal - secondary[roundIndex];
    final upper = min(15, 45 - otherTotal);
    secondary[roundIndex] =
        value.clamp(awardedFromCards.clamp(0, upper), upper).toInt();
    _changed();
  }

  // Snapshot only secondary-related actions so mistakes can be undone.
  Map<String, dynamic> _snapshot() => {
        'remaining': remaining.map((e) => e.toJson()).toList(),
        'active': active.map((e) => e.toJson()).toList(),
        'resolved': resolved.map((e) => e.toJson()).toList(),
        'secondary': List<int>.of(secondary),
        'cp': cp,
        'drawsUsed': drawsUsed,
        'drawsByRound': List<int>.of(drawsByRound),
        'cpDiscardedRounds': cpDiscardedRounds.toList(),
        'redrawUsed': redrawUsed,
        'endTurnCpClaimed': endTurnCpClaimed,
        'phase': phase,
      };
  void _checkpoint() => _undoState = jsonEncode(_snapshot());
  bool undoSecondaryAction() {
    if (_undoState == null) return false;
    final j = Map<String, dynamic>.from(jsonDecode(_undoState!) as Map);
    remaining = _readCards(j['remaining']);
    active = _readCards(j['active']);
    resolved = ((j['resolved'] as List?) ?? [])
        .map((e) =>
            ResolvedSecondary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final values = (j['secondary'] as List).cast<num>();
    for (var i = 0; i < 5; i++) {
      secondary[i] = values[i].toInt();
    }
    cp = (j['cp'] as num).toInt();
    drawsUsed = (j['drawsUsed'] as num).toInt();
    final savedDraws = (j['drawsByRound'] as List).cast<num>();
    for (var i = 0; i < 5; i++) {
      drawsByRound[i] = savedDraws[i].toInt();
    }
    cpDiscardedRounds
      ..clear()
      ..addAll(
          (j['cpDiscardedRounds'] as List).cast<num>().map((e) => e.toInt()));
    redrawUsed = j['redrawUsed'] == true;
    endTurnCpClaimed = j['endTurnCpClaimed'] == true;
    phase = j['phase'] as String;
    _undoState = null;
    _changed();
    return true;
  }

  bool drawOne() {
    if (!hasGame || phase != 'command' || drawsUsed >= 2 || remaining.isEmpty) {
      return false;
    }
    _checkpoint();
    active.add(remaining.removeLast());
    drawsUsed++;
    drawsByRound[round - 1] = drawsUsed;
    _changed();
    return true;
  }

  int drawTwo() {
    if (!hasGame || phase != 'command' || drawsUsed >= 2 || remaining.isEmpty) {
      return 0;
    }
    _checkpoint();
    var count = 0;
    while (drawsUsed < 2 && remaining.isNotEmpty) {
      active.add(remaining.removeLast());
      drawsUsed++;
      drawsByRound[round - 1] = drawsUsed;
      count++;
    }
    _changed();
    return count;
  }

  void beginPlay() {
    if (phase == 'command') {
      phase = 'playing';
      _changed();
    }
  }

  void beginEndTurn() {
    if (phase != 'end') {
      phase = 'end';
      _changed();
    }
  }

  bool redraw(String id) {
    if (!hasGame ||
        phase != 'command' ||
        redrawUsed ||
        cp < 1 ||
        remaining.isEmpty) {
      return false;
    }
    final index = active.indexWhere((e) => e.id == id);
    if (index < 0) return false;
    _checkpoint();
    final card = active.removeAt(index);
    resolved.add(ResolvedSecondary(
        card: card, round: round, awarded: 0, completed: false));
    active.add(remaining.removeLast());
    redrawUsed = true;
    cp--;
    _changed();
    return true;
  }

  // Card-specific free replacement: when-drawn conditions must be confirmed by the player.
  bool replaceSpecial(String id) {
    if (!hasGame || remaining.isEmpty) return false;
    final index = active.indexWhere((e) => e.id == id);
    if (index < 0) return false;
    final name = active[index].id;
    final eligible = <String>{
      'a_grievous_blow',
      'bring_it_down',
      'behind_enemy_lines',
      'defend_stronghold',
      'forward_position',
      'cleanse',
      'plunder'
    };
    if (!eligible.contains(name)) return false;
    if (<String>{'behind_enemy_lines', 'defend_stronghold', 'forward_position'}
            .contains(name) &&
        round != 1) {
      return false;
    }
    if (name == 'cleanse' && !active.any((e) => e.id == 'plunder')) {
      return false;
    }
    if (name == 'plunder' && !active.any((e) => e.id == 'cleanse')) {
      return false;
    }
    _checkpoint();
    final card = active.removeAt(index);
    remaining.add(card);
    remaining.shuffle(Random());
    active.add(remaining.removeLast());
    _changed();
    return true;
  }

  // One CP total for one or more cards discarded at end of your turn.
  bool discardForCp(List<String> ids) {
    if (!hasGame || phase != 'end' || endTurnCpClaimed || ids.isEmpty) {
      return false;
    }
    if (ids.toSet().length != ids.length) return false;
    if (!ids.every((id) => active.any((e) => e.id == id))) return false;
    _checkpoint();
    for (final id in ids) {
      final index = active.indexWhere((e) => e.id == id);
      final card = active.removeAt(index);
      resolved.add(ResolvedSecondary(
          card: card, round: round, awarded: 0, completed: false));
    }
    cp++;
    endTurnCpClaimed = true;
    cpDiscardedRounds.add(round);
    _changed();
    return true;
  }

  static List<SecondaryObjective> _readCards(dynamic values) =>
      ((values as List?) ?? [])
          .map((e) =>
              SecondaryObjective.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

  int allowedAward(SecondaryObjective card) {
    if (!active.any((a) => a.id == card.id)) return 0;
    final availableRound = 15 - secondary[round - 1];
    final availableGame = 45 - secondaryTotal;
    return max(0, min(card.points, min(availableRound, availableGame)));
  }

  bool complete(String id, int award) {
    final index = active.indexWhere((c) => c.id == id);
    if (index < 0) return false;
    final card = active[index];
    // Only a scoring option on the card is valid (legacy cards use the old range).
    if (card.scoreOptions.isNotEmpty && !card.scoreOptions.contains(award)) {
      return false;
    }
    if (award < 0 || award > allowedAward(card)) return false;
    _checkpoint();
    active.removeAt(index);
    secondary[round - 1] += award;
    resolved.add(ResolvedSecondary(
        card: card, round: round, awarded: award, completed: true));
    _changed();
    return true;
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  void _save() {
    if (!hasGame) return;
    _prefs?.setString(
        'currentGame',
        jsonEncode({
          'hasGame': hasGame,
          'army': army,
          'detachment': detachment,
          'detachments': detachments,
          'mission': mission,
          'deployment': deployment,
          'disposition': disposition,
          'opponentDisposition': opponentDisposition,
          'gameSize': gameSize,
          'round': round,
          'cp': cp,
          'bonus': bonus,
          'primary': primary,
          'secondary': secondary,
          'remaining': remaining.map((e) => e.toJson()).toList(),
          'active': active.map((e) => e.toJson()).toList(),
          'resolved': resolved.map((e) => e.toJson()).toList(),
          'drawsUsed': drawsUsed,
          'drawsByRound': drawsByRound,
          'cpDiscardedRounds': cpDiscardedRounds.toList(),
          'redrawUsed': redrawUsed,
          'endTurnCpClaimed': endTurnCpClaimed,
          'phase': phase,
        }));
  }

  void _restore(Map<String, dynamic> j) {
    hasGame = j['hasGame'] == true;
    army = j['army'] as String? ?? army;
    detachment = j['detachment'] as String? ?? detachment;
    // Older saved games stored one detachment as a string.
    final savedNames =
        (j['detachments'] as List?)?.cast<String>() ?? [detachment];
    final restoredSize = (j['gameSize'] as num?)?.toInt() ?? gameSize;
    detachments = ArmyOptions.sanitize(army, restoredSize, savedNames);
    if (ArmyOptions.optionsFor(army).isNotEmpty && detachments.isEmpty) {
      detachments = [ArmyOptions.initialDetachment(army)];
    }
    detachment = detachments.isEmpty ? '' : detachments.first;
    mission = j['mission'] as String? ?? mission;
    deployment = j['deployment'] as String? ?? deployment;
    disposition = j['disposition'] as String? ?? disposition;
    opponentDisposition =
        j['opponentDisposition'] as String? ?? opponentDisposition;
    gameSize = (j['gameSize'] as num?)?.toInt() ?? gameSize;
    round = ((j['round'] as num?)?.toInt() ?? 1).clamp(1, 5).toInt();
    cp = max(0, (j['cp'] as num?)?.toInt() ?? 0);
    bonus = ((j['bonus'] as num?)?.toInt() ?? 0).clamp(0, 10).toInt();
    final p = (j['primary'] as List?)?.cast<num>() ?? [];
    final s = (j['secondary'] as List?)?.cast<num>() ?? [];
    for (var i = 0; i < 5; i++) {
      primary[i] = i < p.length ? p[i].toInt().clamp(0, 15).toInt() : 0;
      secondary[i] = i < s.length ? s[i].toInt().clamp(0, 15).toInt() : 0;
    }
    List<SecondaryObjective> readCards(dynamic values) => ((values as List?) ??
            [])
        .map((e) =>
            SecondaryObjective.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    remaining = readCards(j['remaining']);
    active = readCards(j['active']);
    resolved = ((j['resolved'] as List?) ?? [])
        .map((e) =>
            ResolvedSecondary.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    drawsUsed = (j['drawsUsed'] as num?)?.toInt() ?? 0;
    final draws = (j['drawsByRound'] as List?)?.cast<num>() ?? [];
    for (var i = 0; i < 5; i++) {
      drawsByRound[i] = i < draws.length
          ? draws[i].toInt()
          : (i == round - 1 ? drawsUsed : 0);
    }
    cpDiscardedRounds
      ..clear()
      ..addAll(((j['cpDiscardedRounds'] as List?) ?? [])
          .cast<num>()
          .map((e) => e.toInt()));
    redrawUsed = j['redrawUsed'] == true;
    endTurnCpClaimed = j['endTurnCpClaimed'] == true;
    phase = j['phase'] as String? ?? 'command';
  }
}
