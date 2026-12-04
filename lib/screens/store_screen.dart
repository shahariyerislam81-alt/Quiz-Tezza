import 'package:flutter/material.dart';
import '../services/billing_service.dart';
import '../services/theme_controller.dart';
import '../services/wallet.dart';

String _bn(int n) {
  const d = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  return n.toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final BillingService _b = BillingService.instance;

  @override
  void initState() {
    super.initState();
    _b.addListener(_onBilling);
  }

  @override
  void dispose() {
    _b.removeListener(_onBilling);
    super.dispose();
  }

  void _onBilling() {
    final msg = _b.message;
    if (msg != null && mounted) {
      _b.clearMessage();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'স্টোর',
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
          listenable: _b,
          builder: (context, _) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                if (_b.loading || _b.busy)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 10),
                    child: LinearProgressIndicator(),
                  ),
                if (!_b.loading && !_b.available) _infoBox(
                  'Google Play এখন পাওয়া যাচ্ছে না। '
                  'ইন্টারনেট ও Play Store চেক করে আবার চেষ্টা করুন।',
                  Icons.info_outline,
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(2, 0, 2, 4),
                  child: Text(
                    'Diamond কিনুন',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 0, 2, 12),
                  child: Text(
                    'প্রতি কুইজে ${_bn(kQuizCost)} diamond লাগে',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textSoft),
                  ),
                ),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: kDiamondPackages.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.92,
                  ),
                  itemBuilder: (context, i) => _card(kDiamondPackages[i]),
                ),
                const SizedBox(height: 14),
                _infoBox(
                  'Google Play দিয়ে নিরাপদ পেমেন্ট। '
                  'দাম আপনার দেশের মুদ্রায় দেখানো হবে।',
                  Icons.shield_outlined,
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _infoBox(String text, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.tint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primaryDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(DiamondPackage p) {
    final pd = _b.products[p.id];
    final price = pd?.price ?? p.fallbackPrice;
    final best = p.id == 'diamond_1000';

    final content = Container(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: best ? AppColors.primary : AppColors.border,
          width: best ? 2 : 1.2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.diamond_outlined,
              size: 32, color: AppColors.primary),
          const SizedBox(height: 4),
          Text(
            _bn(p.diamonds),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const Text(
            'Diamond',
            style: TextStyle(fontSize: 11, color: AppColors.textSoft),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 38,
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 38),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: _b.busy ? null : () => _b.buy(p.id),
              child: Text(price),
            ),
          ),
        ],
      ),
    );

    if (!best) return content;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: content),
        Positioned(
          top: -9,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.tint,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary),
              ),
              child: const Text(
                'সেরা মূল্য',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
