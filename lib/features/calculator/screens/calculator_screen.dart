import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async'; // এই লাইনটি ফাইলের শুরুতে যোগ করুন
import '../../../core/providers/calculator_display_provider.dart';
import '../../../core/providers/history_provider.dart' show HistoryProvider;
import '../../../core/providers/language_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/backup_db_helper.dart';
import '../../../models/backup_model.dart';
import '../../../shared/widgets/app_bottom_navigation.dart';
import '../../../shared/widgets/app_drawer.dart';
import '../../../shared/widgets/back_navigation_handler.dart';
import '../../../utils/helpers/sound_manager.dart';
import '../widgets/calculator_button.dart';
import '../widgets/calculator_display.dart';

// ক্যালকুলেটর স্ক্রিন - মূল ক্যালকুলেটর ইন্টারফেস
class CalculatorScreen extends StatefulWidget {
  final String? initialExpression; // প্রাথমিক এক্সপ্রেশন (যদি থাকে)
  
  const CalculatorScreen({super.key, this.initialExpression});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> with WidgetsBindingObserver{


  final TextEditingController _inputController = TextEditingController(); // ব্যবহারকারীর ইনপুট এক্সপ্রেশন
  String _result = ''; // গণনার ফলাফল
  final TextEditingController _nameController = TextEditingController(); // নাম ইনপুট কন্ট্রোলার
  // প্রতিটি ট্যাবের জন্য একটি স্বতন্ত্র PageStorageKey তৈরি করুন

  // --- নতুন এই ভ্যারিয়েবলটি যোগ করুন ---
  // Timer? _debounceTimer;

  // --- নতুন এই দুটি ভ্যারিয়েবল যোগ করুন ---
  Timer? _debounceTimer;
  CalculatorDisplayProvider? _historyProviderRef; // Provider এর রেফারেন্স রাখার জন্য

  LanguageProvider? _languageProvider;
  bool _isInitialBuild = true;



  final TextEditingController _noteController = TextEditingController(); // নোট ইনপুট কন্ট্রোলার
  final SoundManager _soundManager = SoundManager(); // সাউন্ড ম্যানেজার
  
  // Memoization caches for digit conversion
  final Map<String, String> _banglaConversionCache = {};
  final Map<String, String> _englishConversionCache = {};

  @override
  void initState() {
    super.initState();
    // WidgetsBindingObserver রেজিস্ট্রেশন করুন
    WidgetsBinding.instance.addObserver(this);
    _inputController.addListener(_autoCalculate);

    // --- এই দুটি লাইন যোগ করুন ---
    // context ব্যবহার করে Provider এর রেফারেন্সটি এখানে সংরক্ষণ করুন
    // _historyProviderRef = Provider.of<CalculatorDisplayProvider>(context, listen: false);


    // যদি প্রাথমিক এক্সপ্রেশন থাকে তবে তা সেট করুন
    if (widget.initialExpression != null) {
      _inputController.text = widget.initialExpression!;

    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLastHistory();
    });
  }
  // --- এই নতুন মেথডটি যুক্ত করুন ---
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    // যখন অ্যাপটি inactive বা paused হবে, তখন হিস্টোরি সেভ করুন
    if (state == AppLifecycleState.inactive || state == AppLifecycleState.paused) {
      _saveHistoryOnExit();
    }
  }

  // --- এই নতুন ফাংশনটি যুক্ত করুন ---
  void _saveHistoryOnExit() {

    final String currentInput = _inputController.text;
    final String currentResult = _result;

    // যদি ইনপুট বক্স খালি থাকে, তাহলে কিছু সেভ করার দরকার নেই
    if (currentInput.isEmpty) {
      return;
    }

    // Provider অ্যাক্সেস করুন
    // context ব্যবহার করার সময় mounted চেক করা একটি ভালো অভ্যাস
    final historyProvider = _historyProviderRef;

    if (historyProvider != null) {
      String? lastExpression = historyProvider.getLastHistory();
      if (lastExpression != currentInput) {
        historyProvider.addToHistory(currentInput, currentResult);
        print('History saved on exit: $currentInput = $currentResult');
      }

    }
  }
  void _loadLastHistory() {
    final disTxtProvider = Provider.of<CalculatorDisplayProvider>(context, listen: false);
    String? lastHistoryExpression = disTxtProvider.getLastHistory();

    if (lastHistoryExpression != null && lastHistoryExpression.isNotEmpty) {
      setState(() {
        _inputController.text = lastHistoryExpression;
        // কার্সর লেখার শেষে সেট করুন
        _inputController.selection = TextSelection.fromPosition(
          TextPosition(offset: _inputController.text.length),
        );
      });
      _autoCalculate(); // লোড করার পর ফলাফল গণনা করুন
    }
  }

  Widget _buildButton(String text, {bool isOperator = false, bool isClear = false, double? width, double? height}) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla;
    String buttonText = text;

    if (isBangla) {
      buttonText = _convertToBanglaDigits(text);
    }

    return RepaintBoundary(
      child: CalculatorButton(
        text: buttonText,
        onPressed: () => _onButtonPressed(text),
        isOperator: isOperator,
        isClear: isClear,
        width: width,
        height: height,
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // --- এই লাইনটি এখানে যোগ করুন ---
    // Provider-এর রেফারেন্স এখানে সংরক্ষণ করা সবচেয়ে নিরাপদ
    _historyProviderRef ??= Provider.of<CalculatorDisplayProvider>(context, listen: false);

    final newProvider = Provider.of<LanguageProvider>(context);

    // শুধুমাত্র provider instance পরিবর্তন হলে বা প্রথমবার বিল্ড হলে listener যোগ করুন
    if (_languageProvider != newProvider) {
      _languageProvider?.removeListener(
          _onLanguageChange); // পুরানো listener সরানো
      _languageProvider = newProvider;
      _languageProvider?.addListener(
          _onLanguageChange); // নতুন listener যোগ করা
    }

    // প্রথমবার বিল্ড হওয়ার পর ভাষা অনুযায়ী টেক্সট আপডেট করুন
    // এটি PageStorage থেকে মান পুনরুদ্ধার হওয়ার পর কাজ করবে
    if (_isInitialBuild) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onLanguageChange();
      });
      _isInitialBuild = false;
    }

    final expression = ModalRoute.of(context)?.settings.arguments as String?;
    if (expression != null) {
      _inputController.text = expression;
    }
  }

  void _onLanguageChange() {
    final currentText = _inputController.text;
    if (currentText.isNotEmpty) {
      // ভাষা অনুযায়ী টেক্সট রূপান্তর করুন
      final convertedText = _languageProvider?.convertNumbers(currentText);
      // কার্সরের অবস্থান ঠিক রেখে টেক্সট আপডেট করুন
      final selection = _inputController.selection;
      _inputController.text = convertedText ?? currentText;
      // কার্সরের অবস্থান ঠিক রাখার চেষ্টা করুন
      if (selection.baseOffset <= _inputController.text.length) {
        _inputController.selection = selection;
      }
    }
  }


  @override
  void dispose() {

    // ১. হিস্টোরি সেভ করার জন্য ফাংশনটি কল করুন
    _saveHistoryOnExit();

    // ২. Observer এবং Listener রিমুভ করুন
    WidgetsBinding.instance.removeObserver(this);
    _inputController.removeListener(_autoCalculate);
    _languageProvider?.removeListener(_onLanguageChange);

    // কন্ট্রোলারগুলি মুক্ত করুন
    _inputController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    _debounceTimer?.cancel();
    // ক্যাশ পরিষ্কার করুন
    _banglaConversionCache.clear();
    _englishConversionCache.clear();
    super.dispose();
  }
  
  // ক্যালকুলেশন সংরক্ষণের জন্য ডায়ালগ দেখায়
  void _showSaveDialog(String expression, String result) {
    // প্রথমে ক্যালকুলেশনটি ইতিহাসে সংরক্ষণ করুন
    final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
    historyProvider.addCalculation(expression, result);
    
    // ভাষার পছন্দ পান
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla;
    
    // কন্ট্রোলার রিসেট করুন
    _nameController.text = '';
    _noteController.text = '';
    
    // নাম এবং নোট যোগ করার জন্য ডায়ালগ দেখান
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isBangla ? 'ক্যালকুলেশন সংরক্ষণ করুন' : 'Save Calculation'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isBangla 
                    ? 'ক্যালকুলেশন সফলভাবে সংরক্ষিত হয়েছে। আপনি এটিকে একটি নাম এবং নোট দিতে পারেন।' 
                    : 'Calculation saved successfully. You can give it a name and note.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: isBangla ? 'নাম' : 'Name',
                  hintText: isBangla ? 'ক্যালকুলেশন নাম দিন' : 'Give calculation a name',
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _noteController,
                decoration: InputDecoration(
                  labelText: isBangla ? 'নোট' : 'Note',
                  hintText: isBangla ? 'নোট যোগ করুন' : 'Add a note',
                ),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBangla ? 'বাতিল' : 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              _showSaveToBackupDialog(expression, result);
            },
            child: Text(isBangla ? 'ব্যাকআপে সংরক্ষণ' : 'Save to Backup'),
          ),
          TextButton(
            onPressed: () {
              // সর্বশেষ এন্ট্রি পান (যেটি আমরা এইমাত্র যোগ করেছি)
              final entries = historyProvider.entries;
              if (entries.isNotEmpty) {
                final lastEntry = entries.last;
                
                // নাম এবং নোট আপডেট করুন যদি প্রদান করা হয়
                if (_nameController.text.isNotEmpty) {
                  historyProvider.updateEntryName(lastEntry, _nameController.text, isBangla);
                }
                
                if (_noteController.text.isNotEmpty) {
                  historyProvider.updateEntryNote(lastEntry, _noteController.text, isBangla);
                }

              }
              
              Navigator.pop(context);
            },
            child: Text(isBangla ? 'সংরক্ষণ' : 'Save'),
          ),
        ],
      ),
      );
    
  }

  void _showSaveToBackupDialog(String expression, String result) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla;
    String selectedCategory = 'Daily'; // ডিফল্ট ক্যাটেগরি

    showDialog(
      context: context,
      // সমাধান: এখানে StatefulBuilder ব্যবহার করা হয়েছে, যাতে Dropdown কাজ করে
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(isBangla ? 'ব্যাকআপে সংরক্ষণ করুন' : 'Save to Backup'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButton<String>(
                  value: selectedCategory,
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setDialogState(() { // setState এর পরিবর্তে setDialogState ব্যবহার করুন
                        selectedCategory = newValue;
                      });
                    }
                  },
                  items: <String>['Daily', 'Work', 'Personal']
                      .map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(isBangla ? 'বাতিল' : 'Cancel'),
              ),
              TextButton(
                onPressed: () async {
                  // সমাধান: async গ্যাপের জন্য context ব্যবহারের সতর্কতা এড়াতে
                  final navigator = Navigator.of(context);

                  // এখন Backup.create() সঠিকভাবে কাজ করবে
                  final backup = Backup.create(
                    featureType: 'calculator',
                    category: selectedCategory,
                    dataMap: {
                      'expression': expression,
                      'result': result,
                      'timestamp': DateTime.now().toIso8601String(),
                    },
                  );
                  await BackupDBHelper.instance.insertBackup(backup);

                  // দুটি ডায়ালগই বন্ধ করুন
                  navigator.pop(); // Backup ডায়ালগ বন্ধ করবে
                  navigator.pop(); // Save ডায়ালগ বন্ধ করবে
                },
                child: Text(isBangla ? 'সংরক্ষণ' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }
  // অপারেটর চেক করার জন্য হেল্পার ফাংশন
  bool _isOperator(String char) {
    return ['+', '-', '×', '÷', '%'].contains(char);
  }

  // শেষ অক্ষর অপারেটর কিনা চেক করে
  bool _endsWithOperator(String text) {
    if (text.isEmpty) return false;
    return _isOperator(text[text.length - 1]);
  }

  // বাটন চাপার ইভেন্ট হ্যান্ডেল করে
  // void _onButtonPressed(String buttonText) {
  //   // বাটনের শব্দ বাজান
  //   _soundManager.playButtonSound();
  //
  //   final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
  //   final isBangla = languageProvider.isBangla;
  //
  //   String textToInsert = buttonText;
  //   if (isBangla) {
  //     textToInsert = _convertToBanglaDigits(buttonText);
  //   }
  //
  //
  //   String currentInput = _inputController.text;
  //   int cursorPosition = _inputController.selection.baseOffset;
  //
  //   // কার্সর অবস্থান যাচাই করুন
  //   if (cursorPosition < 0 || cursorPosition > currentInput.length) {
  //     cursorPosition = currentInput.length;
  //   }
  //
  //   if (buttonText == 'C') {
  //     // সব কিছু পরিষ্কার করুন
  //     setState(() {
  //       _inputController.clear();
  //       _result = '';
  //     });
  //   } else if (buttonText == '⌫') {
  //     // কার্সরের আগের অক্ষর মুছুন
  //     if (currentInput.isNotEmpty && cursorPosition > 0) {
  //       String newText = currentInput.substring(0, cursorPosition - 1) +
  //                       currentInput.substring(cursorPosition);
  //       int newCursorPosition = cursorPosition - 1;
  //
  //       setState(() {
  //         _inputController.value = TextEditingValue(
  //           text: newText,
  //           selection: TextSelection.collapsed(offset: newCursorPosition),
  //         );
  //       });
  //     }
  //   } else if (buttonText == '=') {
  //     // গণনা করুন
  //     try {
  //       // গণনার জন্য বাংলা সংখ্যাকে ইংরেজি সংখ্যায় রূপান্তর করুন
  //       String expression = _convertToEnglishDigits(currentInput);
  //       String result = _calculateResult(expression);
  //
  //       setState(() {
  //         _result = isBangla ? _convertToBanglaDigits(result) : result;
  //       });
  //
  //       // ক্যালকুলেশন ইতিহাসে সংরক্ষণ করুন এবং ঐচ্ছিকভাবে নাম/নোট যোগ করার ডায়ালগ দেখান
  //       final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
  //       if (themeProvider.showNotePopupOnSave) {
  //         _showSaveDialog(currentInput, _result);
  //       } else {
  //         final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
  //         historyProvider.addCalculation(currentInput, _result);
  //       }
  //     } catch (e) {
  //       setState(() {
  //         _result = 'ত্রুটি';
  //       });
  //     }
  //   } else if (_isOperator(buttonText)) {
  //     // অপারেটর হ্যান্ডলিং - কার্সর অবস্থানে যোগ করুন
  //     if (currentInput.isEmpty && buttonText == '-') {
  //       // খালি ইনপুটে মাইনাস সাইন (নেগেটিভ সংখ্যার জন্য) অনুমোদিত
  //       setState(() {
  //         _inputController.value = TextEditingValue(
  //           text: buttonText,
  //           selection: TextSelection.collapsed(offset: 1),
  //         );
  //       });
  //     } else if (currentInput.isNotEmpty) {
  //       // কার্সর অবস্থানে অপারেটর যোগ করুন
  //       String beforeCursor = currentInput.substring(0, cursorPosition);
  //       String afterCursor = currentInput.substring(cursorPosition);
  //
  //       // কার্সরের আগের অক্ষর চেক করুন
  //       bool prevIsOperator = beforeCursor.isNotEmpty && _isOperator(beforeCursor[beforeCursor.length - 1]);
  //
  //       if (prevIsOperator) {
  //         // যদি আগের অক্ষর অপারেটর হয়, তাহলে তা প্রতিস্থাপন করুন
  //         beforeCursor = beforeCursor.substring(0, beforeCursor.length - 1);
  //       }
  //
  //       String newText = beforeCursor + buttonText + afterCursor;
  //       int newCursorPosition = beforeCursor.length + 1;
  //
  //       setState(() {
  //         _inputController.value = TextEditingValue(
  //           text: newText,
  //           selection: TextSelection.collapsed(offset: newCursorPosition),
  //         );
  //       });
  //     }
  //   } else {
  //     // সংখ্যা বা দশমিক বিন্দু কার্সর অবস্থানে যোগ করুন
  //     String beforeCursor = currentInput.substring(0, cursorPosition);
  //     String afterCursor = currentInput.substring(cursorPosition);
  //     String newText = beforeCursor + textToInsert + afterCursor;
  //     int newCursorPosition = cursorPosition + textToInsert.length;
  //
  //     setState(() {
  //       _inputController.value = TextEditingValue(
  //         text: newText,
  //         selection: TextSelection.collapsed(offset: newCursorPosition),
  //       );
  //     });
  //   }
  // }

  // গাণিতিক এক্সপ্রেশন গণনা করে
// lib/features/calculator/screens/calculator_screen.dart

// গাণিতিক এক্সপ্রেশন গণনা করে
  String _calculateResult(String expression) {
    // স্ট্যান্ডার্ড অপারেটরগুলির জন্য প্রতিস্থাপন
    expression = expression.replaceAll('×', '*').replaceAll('÷', '/');

    try {
      // ধাপ ১: শতকরা (%) গণনা হ্যান্ডেল করুন
      // উদাহরণ: "100+50%" কে "100+50" তে রূপান্তর করা হবে
      if (expression.contains('%')) {
        // ডান থেকে বামে শতকরা খুঁজুন যাতে নেস্টেড গণনা সঠিক হয়
        while (expression.contains('%')) {
          int percentIndex = expression.lastIndexOf('%');

          // শতকরা চিহ্নের আগের সংখ্যাটি খুঁজুন
          int startIndex = -1;
          for (int i = percentIndex - 1; i >= 0; i--) {
            if (['+', '-', '*', '/'].contains(expression[i])) {
              startIndex = i;
              break;
            }
          }

          // এক্সপ্রেশনের অংশটি বের করুন (যেমন: "100+50%")
          String part = expression.substring(startIndex + 1, percentIndex);
          double value = double.parse(part);

          String result;
          if (startIndex == -1) {
            // শুধু একটি সংখ্যা এবং %, যেমন "50%"
            result = (value / 100).toString();
          } else {
            // একটি সম্পূর্ণ এক্সপ্রেশন, যেমন "100+50%"
            // বেস ভ্যালু গণনা করুন
            String baseExpression = expression.substring(0, startIndex);
            // এখানে একটি সহজ গণনা ব্যবহার করা হচ্ছে, জটিল এক্সপ্রেশনের জন্য পার্সার প্রয়োজন
            double baseValue = _calculateSimpleExpression(baseExpression);

            result = (baseValue * value / 100).toString();
          }

          expression = expression.substring(0, startIndex + 1) + result + expression.substring(percentIndex + 1);
        }
      }

      // ধাপ ২: BODMAS/PEMDAS অর্ডারে গণনা করুন (গুণ এবং ভাগ আগে)
      double finalResult = _calculateSimpleExpression(expression);

      // ফলাফল ফরম্যাট করুন
      if (finalResult == finalResult.toInt()) {
        return finalResult.toInt().toString();
      } else {
        // অপ্রয়োজনীয় শূন্য এড়াতে ফরম্যাটিং
        return finalResult.toString().replaceAll(RegExp(r'([.]*0)(?!.*\d)'), '');
      }
    } catch (e) {
      // debugPrint('Calculation Error: $e'); // ডিবাগিং এর জন্য
      return 'Error';
    }
  }

// BODMAS/PEMDAS নিয়ম অনুসরণ করে এক্সপ্রেশন গণনা করে
  double _calculateSimpleExpression(String expression) {
    // মাইনাস দিয়ে শুরু হওয়া সংখ্যা হ্যান্ডেল করার জন্য প্যাডিং
    if (expression.startsWith('-')) {
      expression = '0' + expression;
    }

    // এক্সপ্রেশনকে সংখ্যা এবং অপারেটরে বিভক্ত করুন
    List<String> tokens = expression.split(RegExp(r'(?<=[-+*/])|(?=[-+*/])'));

    // গুণ এবং ভাগ আগে করুন
    List<dynamic> newTokens = [];
    for (int i = 0; i < tokens.length; i++) {
      if ((tokens[i] == '*' || tokens[i] == '/') && newTokens.isNotEmpty) {
        double left = newTokens.removeLast();
        String operator = tokens[i];
        double right = double.parse(tokens[i + 1]);

        if (operator == '*') {
          newTokens.add(left * right);
        } else {
          if (right == 0) throw Exception('Division by zero');
          newTokens.add(left / right);
        }
        i++; // পরবর্তী সংখ্যাটি স্কিপ করুন
      } else {
        newTokens.add(double.tryParse(tokens[i]) ?? tokens[i]);
      }
    }

    // তারপর যোগ এবং বিয়োগ করুন
    double result = 0;
    String currentOperator = '+';

    for (var token in newTokens) {
      if (token is double) {
        if (currentOperator == '+') {
          result += token;
        } else {
          result -= token;
        }
      } else {
        currentOperator = token;
      }
    }

    return result;
  }


  // ইংরেজি সংখ্যাকে বাংলা সংখ্যায় রূপান্তর করে (with memoization)
  String _convertToBanglaDigits(String number) {
    if (_banglaConversionCache.containsKey(number)) {
      return _banglaConversionCache[number]!;
    }
    
    const Map<String, String> digitMap = {
      '0': '০',
      '1': '১',
      '2': '২',
      '3': '৩',
      '4': '৪',
      '5': '৫',
      '6': '৬',
      '7': '৭',
      '8': '৮',
      '9': '৯',
      '.': '.',
    };

    final result = number.split('').map((char) => digitMap[char] ?? char).join('');
    _banglaConversionCache[number] = result;
    return result;
  }

  // বাংলা সংখ্যাকে ইংরেজি সংখ্যায় রূপান্তর করে (with memoization)
  String _convertToEnglishDigits(String number) {
    if (_englishConversionCache.containsKey(number)) {
      return _englishConversionCache[number]!;
    }
    
    const Map<String, String> digitMap = {
      '০': '0',
      '১': '1',
      '২': '2',
      '৩': '3',
      '৪': '4',
      '৫': '5',
      '৬': '6',
      '৭': '7',
      '৮': '8',
      '৯': '9',
    };

    final result = number.split('').map((char) => digitMap[char] ?? char).join('');
    _englishConversionCache[number] = result;
    return result;
  }

  @override
  Widget build(BuildContext context) {

    final languageProvider = Provider.of<LanguageProvider>(context);

    final bool isBangla = languageProvider.isBangla;
    
    // নেভিগেশন প্রোভাইডারে বর্তমান রুট আপডেট করুন
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
      navigationProvider.updateRoute(AppRoutes.calculator);
    });

    return BackNavigationHandler(
        isMainScreen: true,
        child: Scaffold(
          appBar: AppBar(
            title: Text(isBangla ? 'ক্যালকুলেটর' : 'Calculator'),
            actions: [
              IconButton(
                icon: const Icon(Icons.history),
                onPressed: () {
                  Navigator.pushNamed(context, '/history');
                },
              ),
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.pushNamed(context, '/settings');
                },
              ),
            ],
          ),
          drawer: const AppDrawer(),
          bottomNavigationBar: const AppBottomNavigation(currentIndex: 0),
          body: Column(
                                children: [
          // ক্যালকুলেটর ডিসপ্লে
          CalculatorDisplay(
            inputController: _inputController,
            result: _result,

          ),

          // ক্যালকুলেটর বাটনগুলি
          Expanded(
            child: OrientationBuilder(
              builder: (context, orientation) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  child: orientation == Orientation.portrait
                      ? Column(
                          children: [
                            _buildButtonRow(['C', '⌫', '%', '÷']),
                            _buildButtonRow(['7', '8', '9', '×']),
                            _buildButtonRow(['4', '5', '6', '-']),
                            _buildButtonRow(['1', '2', '3', '+']),
                            _buildButtonRow(['0', '.', '=', '']),
                          ],
                        )
                      : Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  _buildButtonRow(['C', '⌫', '%', '÷']),
                                  _buildButtonRow(['7', '8', '9', '×']),
                                  _buildButtonRow(['4', '5', '6', '-']),
                                  _buildButtonRow(['1', '2', '3', '+']),
                                  _buildButtonRow(['0', '.', '=', '']),
                                ],
                              ),
                            ),
                            // Add more layout adjustments for landscape if needed
                          ],
                        ),
                );
              },
            ),
          ),
                                ],
                              )

        ));


  }


  // lib/features/calculator/screens/calculator_screen.dart

// ... (ফাংশনের উপরের অংশ যেমন আছে তেমনই থাকবে)

  // lib/features/calculator/screens/calculator_screen.dart




    // শেষ ইনপুট
  String? _lastHistoryAdded;     // history-তে শেষ added value

  void _onInputChanged() {
    final currentInput = _inputController.text;
    // history থেকে শেষ expression নাও যদি প্রথমবার
    final historyProvider = _historyProviderRef;
    _lastHistoryAdded ??= historyProvider?.getLastHistory();

    debugPrint("_onInputChanged _lastHistoryAdded: $_lastHistoryAdded");
    // ইনপুট ফাঁকা হলে টাইমার cancel
    if (currentInput.isEmpty) {
      _debounceTimer?.cancel();
      debugPrint("Input is empty, timer canceled");
      return;
    }

    // আগের টাইমার cancel
    _debounceTimer?.cancel();

    // নতুন টাইমার শুরু
    _debounceTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      // আগের history-এর সাথে চেক
      if (_lastHistoryAdded != currentInput) {
        _finalizeCalculation();          // চূড়ান্ত গণনা
        _lastHistoryAdded = currentInput; // history update
        debugPrint("Auto history Added: $currentInput = $_result");
      } else {
        debugPrint("Duplicate expression, history not added");
      }
    });
  }



// স্বয়ংক্রিয়ভাবে ফলাফল গণনা করার চেষ্টা করে
  void _autoCalculate() {
    // যদি আগের কোনো টাইমার চালু থাকে, তবে সেটি বাতিল করুন

    _onInputChanged();

    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final disTxtProvider = Provider.of<CalculatorDisplayProvider>(context, listen: false);

    disTxtProvider.displayText = _inputController.text.isEmpty? "aa" : _inputController.text  ;

    final isBangla = languageProvider.isBangla;
    String currentInput = _inputController.text;

    if (currentInput.isEmpty) {
      if (_result.isNotEmpty) setState(() => _result = '');
      return;
    }
    if(_inputController.text.isEmpty == false){

      disTxtProvider.addToHistory(_inputController.text.toString(), _result);
      String? lastHistoryExpression = disTxtProvider.getLastHistory();
      // debugPrint("_inputController.text.isEmpty! ${lastHistoryExpression}");

    }



    if (currentInput.isEmpty) {
      if (_result.isNotEmpty) {
        setState(() {
          _result = '';
        });
      }
      return;
    }

    String expressionToCalculate = currentInput;

    // শেষ অক্ষর যদি অপারেটর হয়, তাহলে গণনার জন্য সেটিকে বাদ দিন
    if (_endsWithOperator(expressionToCalculate)) {
      expressionToCalculate = expressionToCalculate.substring(0, expressionToCalculate.length - 1);
    }

    // যদি এক্সপ্রেশন খালি হয়ে যায় বা আবার অপারেটর দিয়ে শেষ হয় (যেমন "5++" এর ক্ষেত্রে), তবে গণনা করবেন না
    if (expressionToCalculate.isEmpty || _endsWithOperator(expressionToCalculate)) {
      if (_result.isNotEmpty) {
        setState(() {
          _result = '';
        });
      }
      return;
    }

    try {
      String expression = _convertToEnglishDigits(expressionToCalculate);
      String result = _calculateResult(expression);

      String formattedResult = isBangla ? _convertToBanglaDigits(result) : result;
      if (_result != formattedResult) {
        setState(() {
          _result = formattedResult;
        });
      }
    } catch (e) {
      if (_result.isNotEmpty) {
        setState(() {
          _result = '';
        });
      }
    }
  }


// বাটন চাপার ইভেন্ট হ্যান্ডেল করে
  void _onButtonPressed(String buttonText) {
    // বাটনের শব্দ বাজান
    _soundManager.playButtonSound();

    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isBangla = languageProvider.isBangla;

    String textToInsert = buttonText;
    if (isBangla && buttonText.isNotEmpty && '0123456789.'.contains(buttonText[0])) {
      textToInsert = _convertToBanglaDigits(buttonText);
    }

    String currentInput = _inputController.text;
    int cursorPosition = _inputController.selection.baseOffset;

    // কার্সর অবস্থান যাচাই করুন
    if (cursorPosition < 0 || cursorPosition > currentInput.length) {
      cursorPosition = currentInput.length;
    }

    if (buttonText == 'C') {
      // সব কিছু পরিষ্কার করুন
      setState(() {
        _inputController.clear();
        _result = '';
      });
      return; // আর কিছু করার দরকার নেই
    } else if (buttonText == '⌫') {
      // কার্সরের আগের অক্ষর মুছুন
      if (currentInput.isNotEmpty && cursorPosition > 0) {
        String newText = currentInput.substring(0, cursorPosition - 1) +
            currentInput.substring(cursorPosition);
        int newCursorPosition = cursorPosition - 1;

        setState(() {
          _inputController.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newCursorPosition),
          );
        });
      }
    } else if (buttonText == '=') {
      // '=' চাপলে চূড়ান্ত ফলাফল দেখান এবং সংরক্ষণের জন্য প্রস্তুত হন
      _finalizeCalculation();
      return; // এখানে গণনা শেষ, তাই অটো-ক্যালকুলেশনের দরকার নেই
    } else if (_isOperator(buttonText)) {
      // অপারেটর হ্যান্ডলিং
      if (currentInput.isEmpty && buttonText == '-') {
        setState(() {
          _inputController.value = const TextEditingValue(
            text: '-',
            selection: TextSelection.collapsed(offset: 1),
          );
        });
      } else if (currentInput.isNotEmpty) {
        String beforeCursor = currentInput.substring(0, cursorPosition);
        String afterCursor = currentInput.substring(cursorPosition);

        bool prevIsOperator = beforeCursor.isNotEmpty && _isOperator(beforeCursor[beforeCursor.length - 1]);

        if (prevIsOperator) {
          beforeCursor = beforeCursor.substring(0, beforeCursor.length - 1);
        }

        String newText = beforeCursor + buttonText + afterCursor;
        int newCursorPosition = beforeCursor.length + 1;

        setState(() {
          _inputController.value = TextEditingValue(
            text: newText,
            selection: TextSelection.collapsed(offset: newCursorPosition),
          );
        });

      }
    } else {
      // সংখ্যা বা দশমিক বিন্দু যোগ করুন
      String beforeCursor = currentInput.substring(0, cursorPosition);
      String afterCursor = currentInput.substring(cursorPosition);
      String newText = beforeCursor + textToInsert + afterCursor;
      int newCursorPosition = cursorPosition + textToInsert.length;

      setState(() {
        _inputController.value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: newCursorPosition),
        );
      });
    }

    // প্রতিটি ইনপুট পরিবর্তনের পরে অটো-ক্যালকুলেট করুন
    _autoCalculate();
  }


// '=' চাপলে গণনা চূড়ান্ত করে এবং ফলাফল সংরক্ষণ করে
  void _finalizeCalculation() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isBangla = languageProvider.isBangla;
    String currentInput = _inputController.text;

    // timer er age click kore timer close hobe
    if (_debounceTimer?.isActive ?? false) {
      _debounceTimer!.cancel();
    }

    try {
      String expression = _convertToEnglishDigits(currentInput);
      String result = _calculateResult(expression);

      String finalResult = isBangla ? _convertToBanglaDigits(result) : result;

      setState(() {
        _result = finalResult;
      });

      // ক্যালকুলেশন ইতিহাসে সংরক্ষণ করুন এবং ঐচ্ছিকভাবে নাম/নোট যোগ করার ডায়ালগ দেখান
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      if (themeProvider.showNotePopupOnSave) {
        _showSaveDialog(currentInput, finalResult);
      } else {
        final historyProvider = Provider.of<HistoryProvider>(context, listen: false);
        historyProvider.addCalculation(currentInput, finalResult);
      }
    } catch (e) {
      setState(() {
        _result = 'ত্রুটি';
      });
    }
  }

// ... (আপনার ক্লাসের বাকি কোড)



  // বাটনের সারি তৈরি করে
  Widget _buildButtonRow(List<String> buttons) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final buttonWidth = screenWidth / 6; // Assuming 4 buttons per row
    final buttonHeight = screenHeight / 8; // Adjust as needed

    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: buttons.map((buttonText) {
          // খালি বাটন স্লট এড়িয়ে যান
          if (buttonText.isEmpty) {
            return const Expanded(child: SizedBox());
          }
          
          bool isWideButton = buttonText == '=' && buttons.indexOf(buttonText) == 2;

          return Expanded(
            flex: isWideButton ? 2 : 1,
            child: Padding(
              padding: const EdgeInsets.all(4.0),
              child: _buildButton(
                buttonText,
                isOperator: _isOperator(buttonText) || buttonText == '=',
                isClear: buttonText == 'C' || buttonText == '⌫',
                width: isWideButton ? buttonWidth * 2 : buttonWidth,
                height: buttonHeight,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }


}