import 'package:flutter/material.dart';
import '../data/quiz_questions.dart';
import '../services/theme_controller.dart';
import '../services/wallet.dart';

String _bn(int n) {
  const d = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return n.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

const List<String> _weekdays = [
  'সোম',
  'মঙ্গল',
  'বুধ',
  'বৃহ',
  'শুক্র',
  'শনি',
  'রবি',
];

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'আমার স্ট্যাটস',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20),
        ),
        actions: [
          ListenableBuilder(
            listenable: Wallet.instance,
            builder: (_, __) => DiamondChip(value: Wallet.instance.diamonds),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Wallet.instance,
          builder: (context, _) {
            final w = Wallet.instance;
            final answered = w.totalAnswered;
            final correct = w.totalCorrect;
            final wrong = answered - correct;
            final percent =
                answered == 0 ? 0 : (correct * 100 / answered).round();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                _summaryCard(correct, answered, percent),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _smallCard(
                        'সেরা পরপর সঠিক',
                        _bn(w.bestStreak),
                        AppColors.text,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _smallCard(
                        'ভুল উত্তর',
                        _bn(wrong),
                        AppColors.wrong,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _weekCard(w),
                const SizedBox(height: 12),
                _categoryCard(w),
                if (answered == 0)
                  const Padding(
                    padding: EdgeInsets.only(top: 14),
                    child: Text(
                      'একটা কুইজ খেললেই এখানে আপনার ফলাফল দেখা যাবে।',
                      textAlign: TextAlign.center,
                      style:
                          TextStyle(fontSize: 12, color: AppColors.textSoft),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _summaryCard(int correct, int answered, int percent) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'মোট সঠিক উত্তর',
                  style: TextStyle(fontSize: 12, color: Color(0xFFD6E2FF)),
                ),
                const SizedBox(height: 2),
                Text(
                  _bn(correct),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${_bn(answered)} টি প্রশ্নের মধ্যে',
                  style: const TextStyle(
                      fontSize: 12, color: Color(0xFFD6E2FF)),
                ),
              ],
            ),
          ),
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${_bn(percent)}%',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallCard(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: ThemeController.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSoft),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _weekCard(Wallet w) {
    final now = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (i) => DateTime(now.year, now.month, now.day)
          .subtract(Duration(days: 6 - i)),
    );
    final values = days.map((d) => w.correctOn(d)).toList();
    int maxV = 0;
    for (final v in values) {
      if (v > maxV) maxV = v;
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: ThemeController.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'শেষ ৭ দিনের সঠিক উত্তর',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < 7; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            values[i] == 0 ? '' : _bn(values[i]),
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.textSoft),
                          ),
                          const SizedBox(height: 2),
                          Container(
                            height: maxV == 0
                                ? 4
                                : 4 + (values[i] / maxV) * 80,
                            decoration: BoxDecoration(
                              color: i == 6
                                  ? AppColors.primary
                                  : const Color(0xFFBFD2FF),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _weekdays[days[i].weekday - 1],
                            style: const TextStyle(
                                fontSize: 10, color: AppColors.textSoft),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryCard(Wallet w) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: ThemeController.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ক্যাটাগরি অনুযায়ী সঠিক উত্তরের হার',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),
          for (final c in kCategories) _categoryRow(c, w),
        ],
      ),
    );
  }

  Widget _categoryRow(QuizCategory c, Wallet w) {
    final s = w.categoryStats[c.id] ?? [0, 0];
    final total = s[1];
    final ratio = total == 0 ? 0.0 : s[0] / total;
    final pct = (ratio * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                c.title,
                style:
                    const TextStyle(fontSize: 13, color: AppColors.text),
              ),
              Text(
                total == 0 ? '—' : '${_bn(pct)}%',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 7,
              backgroundColor: const Color(0xFFE4ECFF),
              color: c.color,
            ),
          ),
        ],
      ),
    );
  }
}
