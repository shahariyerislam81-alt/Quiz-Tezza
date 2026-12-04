import 'package:flutter/material.dart';
import '../data/quiz_questions.dart';
import '../services/theme_controller.dart';
import '../services/wallet.dart';
import 'quiz_screen.dart';

String _bn(int n) {
  const d = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return n.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenStore;
  const HomeScreen({super.key, required this.onOpenStore});

  Future<void> _lowDialog(BuildContext context) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Diamond কম আছে'),
        content: Text(
          'এই কুইজ খেলতে ${_bn(kQuizCost)} diamond লাগবে। '
          'Store থেকে diamond নিন, অথবা দৈনিক পুরস্কার নিন।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('বন্ধ করুন'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Store এ যান'),
          ),
        ],
      ),
    );
    if (go == true) onOpenStore();
  }

  Future<void> _start(BuildContext context, QuizCategory c) async {
    if (Wallet.instance.diamonds < kQuizCost) {
      await _lowDialog(context);
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('কুইজ শুরু করুন'),
        content: Text(
          'এই কুইজ খেলতে আপনার ${_bn(kQuizCost)} diamond খরচ হবে।',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('না'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('হ্যাঁ'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    if (!Wallet.instance.spend(kQuizCost)) {
      await _lowDialog(context);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => QuizScreen(category: c)),
    );
  }

  void _claim(BuildContext context) {
    final got = Wallet.instance.claimDaily();
    if (got > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_bn(got)} diamond পেয়েছেন')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Quiz Tezza',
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
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                if (Wallet.instance.canClaimDaily) _dailyCard(context),
                const Padding(
                  padding: EdgeInsets.fromLTRB(2, 6, 2, 2),
                  child: Text(
                    'কুইজ ক্যাটাগরি',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(2, 0, 2, 12),
                  child: Text(
                    'একটা বেছে নিন, ১০টা প্রশ্ন আসবে',
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textSoft),
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: kCategories.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  itemBuilder: (context, i) =>
                      _categoryCard(context, kCategories[i]),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _dailyCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 1.2),
      ),
      child: Row(
        children: [
          const Icon(Icons.card_giftcard, color: AppColors.primary, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'দৈনিক পুরস্কার',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                  ),
                ),
                Text(
                  'আজকের ${_bn(kDailyReward)} diamond নিন',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textSoft),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 38,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(72, 38),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: () => _claim(context),
              child: const Text('নিন'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryCard(BuildContext context, QuizCategory c) {
    return Material(
      color: AppColors.card,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _start(context, c),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border, width: 1.2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: c.bg,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(c.icon, size: 30, color: c.color),
              ),
              const SizedBox(height: 12),
              Text(
                c.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '১০ প্রশ্ন · ',
                    style:
                        TextStyle(fontSize: 11, color: AppColors.textSoft),
                  ),
                  const Icon(Icons.diamond_outlined,
                      size: 12, color: AppColors.primary),
                  Text(
                    ' ${_bn(kQuizCost)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
