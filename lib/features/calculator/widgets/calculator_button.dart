import 'package:flutter/material.dart';

// ক্যালকুলেটর বাটন উইজেট - প্রতিটি ক্যালকুলেটর বাটনের জন্য
class CalculatorButton extends StatelessWidget {
  final String text; // বাটনে প্রদর্শিত টেক্সট
  final bool isOperator; // অপারেটর বাটন কিনা (+, -, ×, ÷, =)
  final bool isClear; // ক্লিয়ার বাটন কিনা (C, ⌫)
  final VoidCallback onPressed; // বাটন চাপার ইভেন্ট
  final double? width; // কাস্টম প্রস্থ
  final double? height; // কাস্টম উচ্চতা

  const CalculatorButton({
    super.key,
    required this.text,
    this.isOperator = false,
    this.isClear = false,
    required this.onPressed,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    // বাটনের ধরন অনুযায়ী রঙ নির্ধারণ
    if (isOperator) {
      // অপারেটর বাটনের রঙ (প্রাইমারি থিম রঙ)
      backgroundColor = Theme.of(context).colorScheme.primary;
      textColor = Theme.of(context).colorScheme.onPrimary;
    } else if (isClear) {
      // ক্লিয়ার বাটনের রঙ (লাল)
      backgroundColor = Colors.red.shade400;
      textColor = Colors.white;
    } else {
      // সাধারণ সংখ্যা বাটনের রঙ (থিম অনুযায়ী)
      backgroundColor = Theme.of(context).brightness == Brightness.dark
          ? Colors.grey.shade800
          : Colors.grey.shade200;
      textColor = Theme.of(context).brightness == Brightness.dark
          ? Colors.white
          : Colors.black87;
    }

    return SizedBox(
      width: width,
      height: height,
      child: Material(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(12), // গোলাকার কোণা
      elevation: 2, // ছায়া প্রভাব
      child: InkWell(
        onTap: onPressed, // টাচ ইভেন্ট
        borderRadius: BorderRadius.circular(12),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 24, // ফন্ট সাইজ
              fontWeight: FontWeight.bold, // মোটা ফন্ট
              color: textColor,
            ),
          ),
        ),
      ),
    ),
    );
    
  }
}