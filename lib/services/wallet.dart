import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const int kStartDiamonds = 30;
const int kQuizCost = 10;
const int kDailyReward = 10;

class Wallet extends ChangeNotifier {
  Wallet._();
  static final Wallet instance = Wallet._();

  late SharedPreferences _p;

  int diamonds = 0;
  String playerName = 'Player';
  int highScore = 0;
  int gamesPlayed = 0;
  int totalCorrect = 0;
  int totalAnswered = 0;
  int bestStreak = 0;
  int dailyStreak = 0;
  String lastDaily = '';
  final Map<String, List<int>> categoryStats = {};
  final Map<String, int> dayCorrect = {};
  final Set<String> _handled = {};

  static String dayKey(DateTime d) {
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '${d.year}-$m-$day';
  }

  int get level => 1 + gamesPlayed ~/ 5;

  Future<void> load() async {
    _p = await SharedPreferences.getInstance();
    final isFirst = !(_p.getBool('init') ?? false);
    if (isFirst) {
      diamonds = kStartDiamonds;
      await _p.setBool('init', true);
    } else {
      diamonds = _p.getInt('diamonds') ?? 0;
    }
    playerName = _p.getString('playerName') ?? 'Player';
    highScore = _p.getInt('highScore') ?? 0;
    gamesPlayed = _p.getInt('gamesPlayed') ?? 0;
    totalCorrect = _p.getInt('totalCorrect') ?? 0;
    totalAnswered = _p.getInt('totalAnswered') ?? 0;
    bestStreak = _p.getInt('bestStreak') ?? 0;
    dailyStreak = _p.getInt('dailyStreak') ?? 0;
    lastDaily = _p.getString('lastDaily') ?? '';

    for (final line in _p.getStringList('catStats') ?? <String>[]) {
      final parts = line.split('|');
      if (parts.length == 3) {
        categoryStats[parts[0]] = [
          int.tryParse(parts[1]) ?? 0,
          int.tryParse(parts[2]) ?? 0,
        ];
      }
    }
    for (final line in _p.getStringList('dayCorrect') ?? <String>[]) {
      final parts = line.split('|');
      if (parts.length == 2) {
        dayCorrect[parts[0]] = int.tryParse(parts[1]) ?? 0;
      }
    }
    _handled.addAll(_p.getStringList('handled') ?? <String>[]);
    _save();
  }

  void _save() {
    _p.setInt('diamonds', diamonds);
    _p.setString('playerName', playerName);
    _p.setInt('highScore', highScore);
    _p.setInt('gamesPlayed', gamesPlayed);
    _p.setInt('totalCorrect', totalCorrect);
    _p.setInt('totalAnswered', totalAnswered);
    _p.setInt('bestStreak', bestStreak);
    _p.setInt('dailyStreak', dailyStreak);
    _p.setString('lastDaily', lastDaily);
    _p.setStringList(
      'catStats',
      categoryStats.entries
          .map((e) => '${e.key}|${e.value[0]}|${e.value[1]}')
          .toList(),
    );
    final keys = dayCorrect.keys.toList()..sort();
    while (keys.length > 30) {
      dayCorrect.remove(keys.removeAt(0));
    }
    _p.setStringList(
      'dayCorrect',
      dayCorrect.entries.map((e) => '${e.key}|${e.value}').toList(),
    );
    _p.setStringList('handled', _handled.toList());
  }

  void setName(String name) {
    final n = name.trim();
    if (n.isEmpty) return;
    playerName = n.length > 16 ? n.substring(0, 16) : n;
    _save();
    notifyListeners();
  }

  bool spend(int amount) {
    if (diamonds < amount) return false;
    diamonds -= amount;
    _save();
    notifyListeners();
    return true;
  }

  void addDiamonds(int amount) {
    diamonds += amount;
    _save();
    notifyListeners();
  }

  /// Returns true only the first time this purchase id is seen.
  bool markPurchaseHandled(String id) {
    if (_handled.contains(id)) return false;
    _handled.add(id);
    _save();
    return true;
  }

  bool get canClaimDaily => lastDaily != dayKey(DateTime.now());

  int claimDaily() {
    if (!canClaimDaily) return 0;
    final now = DateTime.now();
    final yesterday = dayKey(now.subtract(const Duration(days: 1)));
    dailyStreak = (lastDaily == yesterday) ? dailyStreak + 1 : 1;
    lastDaily = dayKey(now);
    diamonds += kDailyReward;
    _save();
    notifyListeners();
    return kDailyReward;
  }

  void recordQuiz({
    required String categoryId,
    required int correct,
    required int total,
    required int bestRun,
  }) {
    gamesPlayed += 1;
    totalCorrect += correct;
    totalAnswered += total;
    final score = correct * 10;
    if (score > highScore) highScore = score;
    if (bestRun > bestStreak) bestStreak = bestRun;
    final c = categoryStats[categoryId] ?? [0, 0];
    categoryStats[categoryId] = [c[0] + correct, c[1] + total];
    final today = dayKey(DateTime.now());
    dayCorrect[today] = (dayCorrect[today] ?? 0) + correct;
    _save();
    notifyListeners();
  }

  int correctOn(DateTime d) => dayCorrect[dayKey(d)] ?? 0;
}
