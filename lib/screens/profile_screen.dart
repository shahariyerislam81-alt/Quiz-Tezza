import 'package:flutter/material.dart';
import '../services/theme_controller.dart';
import '../services/wallet.dart';

String _bn(int n) {
  const d = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return n.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

class _BadgeInfo {
  final String title;
  final IconData icon;
  final bool unlocked;
  const _BadgeInfo(this.title, this.icon, this.unlocked);
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (_) => _NameDialog(initial: Wallet.instance.playerName),
    );
    if (result != null) {
      Wallet.instance.setName(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'প্রোফাইল',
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
            final percent = w.totalAnswered == 0
                ? 0
                : (w.totalCorrect * 100 / w.totalAnswered).round();

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                _playerCard(context, w),
                const SizedBox(height: 12),
                GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.7,
                  children: [
                    _stat(Icons.emoji_events_outlined, _bn(w.highScore),
                        'সেরা স্কোর'),
                    _stat(Icons.sports_esports_outlined, _bn(w.gamesPlayed),
                        'কুইজ খেলেছেন'),
                    _stat(Icons.local_fire_department_outlined,
                        '${_bn(w.dailyStreak)} দিন', 'দৈনিক streak'),
                    _stat(Icons.check_circle_outline, '${_bn(percent)}%',
                        'সঠিক উত্তর'),
                  ],
                ),
                const SizedBox(height: 14),
                _badges(w),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.tint,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline,
                          size: 18, color: AppColors.primaryDark),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'আপনার নাম আর সব ফলাফল শুধু এই ফোনে সংরক্ষিত থাকে।',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.primaryDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _playerCard(BuildContext context, Wallet w) {
    final name = w.playerName;
    final letter = name.isEmpty ? '?' : String.fromCharCode(name.runes.first);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Text(
              letter,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'লেভেল ${_bn(w.level)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'নাম বদলান',
            onPressed: () => _editName(context),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
            ),
            icon: const Icon(Icons.edit, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: ThemeController.cardBox(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textSoft),
          ),
        ],
      ),
    );
  }

  Widget _badges(Wallet w) {
    final list = <_BadgeInfo>[
      _BadgeInfo('প্রথম কুইজ', Icons.star_outline, w.gamesPlayed >= 1),
      _BadgeInfo('১০ কুইজ', Icons.bolt, w.gamesPlayed >= 10),
      _BadgeInfo('১০ পরপর সঠিক', Icons.military_tech_outlined,
          w.bestStreak >= 10),
      _BadgeInfo('১০০ সঠিক', Icons.workspace_premium_outlined,
          w.totalCorrect >= 100),
    ];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: ThemeController.cardBox(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ব্যাজ',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final b in list)
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: b.unlocked ? AppColors.tint : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: b.unlocked
                                ? AppColors.tint
                                : const Color(0xFFC5D2F0),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          b.unlocked ? b.icon : Icons.lock_outline,
                          size: 24,
                          color: b.unlocked
                              ? AppColors.primary
                              : const Color(0xFF9AA6C4),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        b.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10,
                          color: b.unlocked
                              ? AppColors.text
                              : AppColors.textSoft,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String initial;
  const _NameDialog({required this.initial});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _c;

  @override
  void initState() {
    super.initState();
    _c = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('আপনার নাম'),
      content: TextField(
        controller: _c,
        autofocus: true,
        maxLength: 16,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'নাম লিখুন',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('বাতিল'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(_c.text),
          child: const Text('সেভ করুন'),
        ),
      ],
    );
  }
}
