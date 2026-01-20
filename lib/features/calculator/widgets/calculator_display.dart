import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/language_provider.dart';

// ক্যালকুলেটর ডিসপ্লে উইজেট - ইনপুট এবং ফলাফল প্রদর্শনের জন্য
class CalculatorDisplay extends StatefulWidget {
  final TextEditingController inputController;
  final String result;

  CalculatorDisplay({
    super.key,
    required this.inputController,
    required this.result,
  });

  @override
  State<CalculatorDisplay> createState() => _CalculatorDisplayState();
}

class _CalculatorDisplayState extends State<CalculatorDisplay> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    widget.inputController.addListener(_scrollListener);
  }

  @override
  void didUpdateWidget(covariant CalculatorDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.inputController != widget.inputController) {
      oldWidget.inputController.removeListener(_scrollListener);
      widget.inputController.addListener(_scrollListener);
    }
  }

  void _scrollListener() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    widget.inputController.removeListener(_scrollListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla; // ভাষা নির্ধারণ

    return Container(
      padding: const EdgeInsets.all(24),
      // থিম অনুযায়ী ব্যাকগ্রাউন্ড রঙ
      color: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey.shade900
          : Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // ইনপুট প্রদর্শন এলাকা (এডিটেবল)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.centerRight, // কন্টেইনার লেভেলে ডান দিকে সারিবদ্ধ
            child: TextField(
              maxLines: 3, // 3 লাইন পর্যন্ত দেখাবে
              minLines: 3, // কমপক্ষে 3 লাইন দেখাবে
              keyboardType: TextInputType.none, // সংখ্যা ইনপুটের জন্য কিবোর্ড
             scrollController: _scrollController,
                  scrollPhysics: AlwaysScrollableScrollPhysics(),
              controller: widget.inputController,
              autofocus: true, // স্বয়ংক্রিয়ভাবে ফোকাস
              // textAlign সরানো হয়েছে কার্সর পজিশন সমস্যার জন্য
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: isBangla ? '০' : '0',
                contentPadding: EdgeInsets.zero,

              ),
             // কিবোর্ড লুকানো
              showCursor: true, // কার্সর দেখানো
              cursorColor: Theme.of(context).colorScheme.primary,
              textDirection: TextDirection.ltr, // বাম থেকে ডান দিকে টেক্সট
            ),
          ),

          // ফলাফল প্রদর্শন এলাকা
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            alignment: Alignment.centerRight,
            child: Text(
              widget.result.isEmpty ? '' : '= ${languageProvider.convertNumbers(widget.result)}', // ফলাফল থাকলে = চিহ্ন সহ দেখান
              style: TextStyle(
                fontSize: 24, // মাঝারি ফন্ট সাইজ
                color: Theme.of(context).colorScheme.primary, // প্রাইমারি রঙ
                fontWeight: FontWeight.bold, // মোটা ফন্ট
              ),
              textAlign: TextAlign.right, // ডান দিকে সারিবদ্ধ
            ),
          ),
        ],
      ),
    );
  }


}