import 'dart:math';
import 'package:flutter/material.dart';
import '../data/quiz_questions.dart';
import '../services/theme_controller.dart';
import '../services/wallet.dart';

class _Q {
  final String text;
  final List<String> options;
  final int answer;
  _Q(this.text, this.options, this.answer);
}

class QuizScreen extends StatefulWidget {
  final QuizCategory category;
  const QuizScreen({super.key, required this.category});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int kCount = 10;

  late List<_Q> _qs;
  int _index = 0;
  int? _selected;
  int _correct = 0;
  int _run = 0;
  int _bestRun = 0;
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    final rnd = Random();
    final src = List<QuizQuestion>.from(widget.category.questions)
      ..shuffle(rnd);
    _qs = src.take(kCount).map((q) {
      final correctText = q.options[q.answer];
      final opts = List<String>.from(q.options)..shuffle(rnd);
      return _Q(q.text, opts, opts.indexOf(correctText));
    }).toList();
  }

  void _pick(int i) {
    if (_selected != null) return;
    setState(() {
      _selected = i;
      if (i == _qs[_index].answer) {
        _correct += 1;
        _run += 1;
        if (_run > _bestRun) _bestRun = _run;
      } else {
        _run = 0;
      }
    });
  }

  void _next() {
    if (_index + 1 >= _qs.length) {
      Wallet.instance.recordQuiz(
        categoryId: widget.category.id,
        correct: _correct,
        total: _qs.length,
        bestRun: _bestRun,
      );
      setState(() {
        _finished = true;
      });
    } else {
      setState(() {
        _index += 1;
        _selected = null;
      });
    }
  }

  Future<void> _confirmExit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('কুইজ ছেড়ে যাবেন?'),
        content: const Text('এখন বের হলে খরচ হওয়া diamond ফেরত পাবেন না।'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('না'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('হ্যাঁ, বের হব'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _finished,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _confirmExit();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.category.title,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          actions: [
            ListenableBuilder(
              listenable: Wallet.instance,
              builder: (_, __) =>
                  DiamondChip(value: Wallet.instance.diamonds),
            ),
            const SizedBox(width: 16),
          ],
        ),
        body: SafeArea(
          child: _finished ? _resultView() : _quizView(),
        ),
      ),
    );
  }

  Widget _quizView() {
    final q = _qs[_index];
    final answered = _selected != null;
    final progress = (_index + (answered ? 1 : 0)) / _qs.length;
    final isLast = _index + 1 >= _qs.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'প্রশ্ন ${_index + 1} / ${_qs.length}',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSoft),
              ),
              Text(
                'সঠিক $_correct',
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSoft),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: const Color(0xFFDCE6FF),
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: ThemeController.cardBox(),
            child: Text(
              q.text,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.text,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                for (int i = 0; i < q.options.length; i++) _option(i),
              ],
            ),
          ),
          if (answered)
            FilledButton(
              onPressed: _next,
              child: Text(isLast ? 'ফলাফল দেখুন' : 'পরের প্রশ্ন'),
            ),
        ],
      ),
    );
  }

  Widget _option(int i) {
    final q = _qs[_index];
    final answered = _selected != null;

    Color bg = AppColors.card;
    Color border = AppColors.border;
    Color fg = AppColors.text;
    IconData? icon;
    Color iconBg = AppColors.primary;

    if (answered) {
      if (i == q.answer) {
        bg = AppColors.correctBg;
        border = AppColors.correct;
        fg = AppColors.primaryDark;
        icon = Icons.check;
        iconBg = AppColors.correct;
      } else if (i == _selected) {
        bg = AppColors.wrongBg;
        border = AppColors.wrong;
        fg = const Color(0xFFB71C1C);
        icon = Icons.close;
        iconBg = AppColors.wrong;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: answered ? null : () => _pick(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border, width: 1.6),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    q.options[i],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ),
                if (icon != null)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 16, color: Colors.white),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _resultView() {
    final total = _qs.length;
    final ratio = _correct / total;
    String msg;
    if (ratio >= 0.8) {
      msg = 'দারুণ! আপনি সত্যিই পারদর্শী';
    } else if (ratio >= 0.5) {
      msg = 'ভালো হয়েছে, আরেকটু চেষ্টা করুন';
    } else {
      msg = 'চিন্তা নেই, আবার চেষ্টা করুন';
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 96,
            height: 96,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.tint,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.emoji_events_outlined,
                size: 52, color: AppColors.primary),
          ),
          const SizedBox(height: 20),
          const Text(
            'কুইজ শেষ!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            msg,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: AppColors.textSoft),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: ThemeController.cardBox(),
            child: Column(
              children: [
                _resultRow('সঠিক উত্তর', '$_correct / $total'),
                const Divider(height: 24),
                _resultRow('ভুল উত্তর', '${total - _correct}'),
                const Divider(height: 24),
                _resultRow('পরপর সঠিক (সেরা)', '$_bestRun'),
                const Divider(height: 24),
                _resultRow('পয়েন্ট', '${_correct * 10}'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('হোমে ফিরুন'),
          ),
        ],
      ),
    );
  }

  Widget _resultRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: AppColors.textSoft),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
      ],
    );
  }
}
