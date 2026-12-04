import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'wallet.dart';

class DiamondPackage {
  final String id;
  final int diamonds;
  final String fallbackPrice;
  const DiamondPackage(this.id, this.diamonds, this.fallbackPrice);
}

const List<DiamondPackage> kDiamondPackages = [
  DiamondPackage('diamond_50', 50, '\$0.49'),
  DiamondPackage('diamond_60', 60, '\$0.51'),
  DiamondPackage('diamond_100', 100, '\$0.99'),
  DiamondPackage('diamond_110', 110, '\$1.01'),
  DiamondPackage('diamond_200', 200, '\$1.99'),
  DiamondPackage('diamond_210', 210, '\$2.01'),
  DiamondPackage('diamond_300', 300, '\$2.99'),
  DiamondPackage('diamond_310', 310, '\$3.01'),
  DiamondPackage('diamond_400', 400, '\$3.99'),
  DiamondPackage('diamond_410', 410, '\$4.01'),
  DiamondPackage('diamond_500', 500, '\$4.99'),
  DiamondPackage('diamond_510', 510, '\$5.01'),
  DiamondPackage('diamond_1000', 1000, '\$9.99'),
  DiamondPackage('diamond_1010', 1010, '\$10.01'),
];

class BillingService extends ChangeNotifier {
  BillingService._();
  static final BillingService instance = BillingService._();

  final InAppPurchase _iap = InAppPurchase.instance;
  StreamSubscription<List<PurchaseDetails>>? _sub;

  final Map<String, ProductDetails> products = {};
  bool available = false;
  bool loading = true;
  bool busy = false;
  String? message;

  Future<void> init() async {
    _sub ??= _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object _) {
        busy = false;
        message = 'পেমেন্টে সমস্যা হয়েছে, আবার চেষ্টা করুন';
        notifyListeners();
      },
    );
    try {
      available = await _iap.isAvailable();
      if (available) {
        final resp = await _iap.queryProductDetails(
          kDiamondPackages.map((e) => e.id).toSet(),
        );
        for (final p in resp.productDetails) {
          products[p.id] = p;
        }
      }
    } catch (_) {
      available = false;
    }
    loading = false;
    notifyListeners();
  }

  void clearMessage() {
    message = null;
  }

  Future<void> buy(String id) async {
    if (busy) return;
    final pd = products[id];
    if (pd == null) {
      message = 'এই package এখন পাওয়া যাচ্ছে না';
      notifyListeners();
      return;
    }
    busy = true;
    message = null;
    notifyListeners();
    try {
      final started = await _iap.buyConsumable(
        purchaseParam: PurchaseParam(productDetails: pd),
      );
      if (!started) {
        busy = false;
        message = 'পেমেন্ট শুরু করা যায়নি';
        notifyListeners();
      }
    } catch (_) {
      busy = false;
      message = 'পেমেন্ট শুরু করা যায়নি';
      notifyListeners();
    }
  }

  int _amountOf(String productId) {
    if (!productId.startsWith('diamond_')) return 0;
    return int.tryParse(productId.substring(8)) ?? 0;
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    for (final p in list) {
      switch (p.status) {
        case PurchaseStatus.pending:
          busy = true;
          message = 'পেমেন্ট pending, একটু অপেক্ষা করুন';
          break;
        case PurchaseStatus.error:
          busy = false;
          message = 'পেমেন্ট হয়নি, আবার চেষ্টা করুন';
          break;
        case PurchaseStatus.canceled:
          busy = false;
          message = 'পেমেন্ট বাতিল করা হয়েছে';
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final key =
              p.purchaseID ?? p.verificationData.serverVerificationData;
          final amount = _amountOf(p.productID);
          if (amount > 0 && Wallet.instance.markPurchaseHandled(key)) {
            Wallet.instance.addDiamonds(amount);
            message = '$amount diamond যোগ হয়েছে';
          }
          busy = false;
          break;
      }
      if (p.pendingCompletePurchase) {
        try {
          await _iap.completePurchase(p);
        } catch (_) {}
      }
    }
    notifyListeners();
  }
}
