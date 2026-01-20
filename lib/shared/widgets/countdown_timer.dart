import 'dart:async';
import 'package:flutter/material.dart';

// কাউন্টডাউন টাইমার উইজেট - নির্দিষ্ট তারিখ পর্যন্ত সময় গণনা
class CountdownTimer extends StatefulWidget {
  final DateTime targetDate; // লক্ষ্য তারিখ

  const CountdownTimer({super.key, required this.targetDate});

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  late Timer _timer; // টাইমার ইনস্যান্স
  Duration _timeRemaining = Duration.zero; // অবশিষ্ট সময়

  @override
  void initState() {
    super.initState();
    // প্রাথমিক অবশিষ্ট সময় গণনা
    _timeRemaining = widget.targetDate.difference(DateTime.now());
    if (_timeRemaining.isNegative) {
      _timeRemaining = Duration.zero; // নেগেটিভ হলৄ শূন্য সেট করা
    }
    
    // প্রতি সেকেন্ডে টাইমার আপডেট
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _timeRemaining = widget.targetDate.difference(DateTime.now());
        if (_timeRemaining.isNegative) {
          _timeRemaining = Duration.zero;
          _timer.cancel(); // সময় শেষ হলে টাইমার বন্ধ করা
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel(); // টাইমার বন্ধ করা
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // সময়ের বিভিন্ন অংশ গণনা
    final days = _timeRemaining.inDays; // দিন
    final hours = _timeRemaining.inHours.remainder(24); // ঘন্টা
    final minutes = _timeRemaining.inMinutes.remainder(60); // মিনিট
    final seconds = _timeRemaining.inSeconds.remainder(60); // সেকেন্ড

    // কাউন্টডাউন টেক্সট প্রদর্শন
    return Text(
      '$days:${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
      style: TextStyle(
        color: Colors.red, // লাল রং
        fontSize: 12,
        fontWeight: FontWeight.bold,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
