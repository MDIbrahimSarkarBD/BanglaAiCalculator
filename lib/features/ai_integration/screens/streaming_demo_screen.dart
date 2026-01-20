import 'package:flutter/material.dart';
import 'package:flutter_streaming_text_markdown/flutter_streaming_text_markdown.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../shared/widgets/app_drawer.dart';
import '../../../shared/widgets/app_bottom_navigation.dart';

// স্ট্রিমিং ডেমো স্ক্রিন - টেক্সট স্ট্রিমিং এর বিভিন্ন স্টাইল প্রদর্শন
class StreamingDemoScreen extends StatefulWidget {
  const StreamingDemoScreen({super.key});

  @override
  State<StreamingDemoScreen> createState() => _StreamingDemoScreenState();
}

class _StreamingDemoScreenState extends State<StreamingDemoScreen> {
  // স্ট্রিমিং সেটিংস ভেরিয়েবল
  bool _wordByWord = false; // শব্দ অনুযায়ী স্ট্রিমিং
  int _chunkSize = 1; // চাঙ্ক সাইজ
  bool _isArabic = false; // আরবি ভাষার জন্য
  Duration _typingSpeed = const Duration(milliseconds: 20); // টাইপিং গতি
  Duration _fadeInDuration = const Duration(milliseconds: 100); // ফেড ইন সময়
  bool _fadeInEnabled = true; // ফেড ইন চালু/বন্ধ
  bool _markdownEnabled = false; // মার্কডাউন চালু/বন্ধ
  Curve _fadeInCurve = Curves.easeOut; // ফেড ইন কার্ভ
  int _resetCounter = 0; // রিসেট কাউন্টার

  // অ্যানিমেশন কার্ভের তালিকা
  final List<MapEntry<String, Curve>> _curves = [
    const MapEntry('Ease Out', Curves.easeOut),
    const MapEntry('Ease In', Curves.easeIn),
    const MapEntry('Elastic Out', Curves.elasticOut),
    const MapEntry('Bounce Out', Curves.bounceOut),
    const MapEntry('Decelerate', Curves.decelerate),
  ];

  // চাঙ্ক সাইজের তালিকা
  final List<MapEntry<String, int>> _chunkSizes = [
    const MapEntry('1', 1),
    const MapEntry('2', 2),
    const MapEntry('3', 3),
    const MapEntry('5', 5),
    const MapEntry('10', 10),
  ];

  // স্ট্রিমিং শুরু করার ফাংশন
  void _startStreaming() {
    setState(() {
      _resetCounter++;
    });
  }

  // সেটিংস আপডেট করার ফাংশন
  void _updateSettings({
    bool? wordByWord,
    int? chunkSize,
    bool? isArabic,
    Duration? typingSpeed,
    Duration? fadeInDuration,
    bool? fadeInEnabled,
    bool? markdownEnabled,
    Curve? fadeInCurve,
  }) {
    setState(() {
      if (wordByWord != null) _wordByWord = wordByWord;
      if (chunkSize != null) _chunkSize = chunkSize;
      if (isArabic != null) _isArabic = isArabic;
      if (typingSpeed != null) _typingSpeed = typingSpeed;
      if (fadeInDuration != null) _fadeInDuration = fadeInDuration;
      if (fadeInEnabled != null) _fadeInEnabled = fadeInEnabled;
      if (markdownEnabled != null) _markdownEnabled = markdownEnabled;
      if (fadeInCurve != null) _fadeInCurve = fadeInCurve;
      _resetCounter++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context); // ভাষা প্রোভাইডার
    final bool isBangla = languageProvider.isBangla; // বাংলা ভাষা চেক
    final theme = Theme.of(context); // থিম

    return DefaultTabController(
      length: 5, // ৫টি ট্যাব
      child: Scaffold(
        appBar: AppBar(
          title: Text(isBangla ? 'স্ট্রিমিং টেক্সট ডেমো' : 'Streaming Text Demo'),
          bottom: TabBar(
            isScrollable: true, // স্ক্রোলযোগ্য ট্যাব
            tabs: [
              Tab(text: isBangla ? 'ChatGPT স্টাইল' : 'ChatGPT Style'),
              Tab(text: isBangla ? 'Claude স্টাইল' : 'Claude Style'),
              Tab(text: isBangla ? 'LaTeX ডেমো' : 'LaTeX Demo'),
              Tab(text: isBangla ? 'কন্ট্রোলার ডেমো' : 'Controller Demo'),
              Tab(text: isBangla ? 'কাস্টম সেটিংস' : 'Custom Settings'),
            ],
          ),
        ),
        drawer: const AppDrawer(), // অ্যাপ ড্রয়ার
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 2), // বটম নেভিগেশন
        // বিভিন্ন ট্যাবের কন্টেন্ট
        body: TabBarView(
          children: [
            ChatGPTDemoPage(isDarkMode: theme.brightness == Brightness.dark),
            ClaudeDemoPage(isDarkMode: theme.brightness == Brightness.dark),
            LaTeXDemoPage(isDarkMode: theme.brightness == Brightness.dark),
            ControllerDemoPage(isDarkMode: theme.brightness == Brightness.dark),
            CustomSettingsPage(
              wordByWord: _wordByWord,
              chunkSize: _chunkSize,
              isArabic: _isArabic,
              typingSpeed: _typingSpeed,
              fadeInDuration: _fadeInDuration,
              fadeInEnabled: _fadeInEnabled,
              markdownEnabled: _markdownEnabled,
              fadeInCurve: _fadeInCurve,
              curves: _curves,
              chunkSizes: _chunkSizes,
              onUpdateSettings: _updateSettings,
              onStartStreaming: _startStreaming,
              resetCounter: _resetCounter,
              isDarkMode: theme.brightness == Brightness.dark,
            ),
          ],
        ),
      ),
    );
  }
}

// ChatGPT স্টাইল ডেমো পেজ - ChatGPT এর মতো টেক্সট স্ট্রিমিং
class ChatGPTDemoPage extends StatefulWidget {
  final bool isDarkMode; // ডার্ক মোড চেক করার জন্য

  const ChatGPTDemoPage({super.key, required this.isDarkMode});

  @override
  State<ChatGPTDemoPage> createState() => _ChatGPTDemoPageState();
}

class _ChatGPTDemoPageState extends State<ChatGPTDemoPage> {
  String _currentText = ''; // বর্তমান টেক্সট
  bool _isStreaming = false; // স্ট্রিমিং চলছে কিনা

  // নমুনা টেক্সট - ChatGPT স্টাইলে
  final String _sampleText = """
# ChatGPT Style Response

Hello! I'm an AI assistant. Here's how I can help you:

## Mathematical Calculations
- Solve complex equations
- Statistical analysis
- Geometric problems

## Programming Help
```python
def fibonacci(n):
    if n <= 1:
        return n
    return fibonacci(n-1) + fibonacci(n-2)
```

## General Knowledge
I can answer questions about:
- Science and technology
- History and culture
- Current events

**Bold text** and *italic text* are supported!

Feel free to ask me anything! 🚀
""";

  // স্ট্রিমিং শুরু করার ফাংশন
  void _startStreaming() {
    if (_isStreaming) return;
    
    setState(() {
      _isStreaming = true;
      _currentText = _sampleText;
    });
    
    // ৫ সেকেন্ড পর রিসেট করা
    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isStreaming = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // কন্ট্রোল কার্ড
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.chat,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'ChatGPT Style Streaming',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isStreaming ? null : _startStreaming,
                    child: Text(_isStreaming ? 'Streaming...' : 'Start Demo'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // স্ট্রিমিং টেক্সট প্রদর্শনের একালাকা
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: StreamingTextMarkdown.chatGPT(
                  key: ValueKey(_isStreaming),
                  text: _isStreaming ? _currentText : '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Claude স্টাইল ডেমো পেজ - Claude AI এর মতো টেক্সট স্ট্রিমিং
class ClaudeDemoPage extends StatefulWidget {
  final bool isDarkMode; // ডার্ক মোড চেক করার জন্য

  const ClaudeDemoPage({super.key, required this.isDarkMode});

  @override
  State<ClaudeDemoPage> createState() => _ClaudeDemoPageState();
}

class _ClaudeDemoPageState extends State<ClaudeDemoPage> {
  String _currentText = ''; // বর্তমান টেক্সট
  bool _isStreaming = false; // স্ট্রিমিং চলছে কিনা

  // Claude স্টাইলের নমুনা টেক্সট
  final String _claudeText = """
# Claude Style Response

I'm Claude, an AI assistant created by Anthropic. I'm here to help with a wide variety of tasks.

## My Capabilities

### Analysis & Research
- Data analysis and interpretation
- Research assistance
- Critical thinking support

### Creative Tasks
- Writing and editing
- Brainstorming ideas
- Creative problem solving

### Technical Help
- Programming assistance
- Code review and debugging
- System design guidance

```javascript
// Example: React component
function WelcomeMessage({ name }) {
  return (
    <div className="welcome">
      <h1>Hello, {name}!</h1>
      <p>Welcome to our application.</p>
    </div>
  );
}
```

## Key Principles
1. **Helpful**: I aim to be genuinely useful
2. **Harmless**: I prioritize safety and ethics
3. **Honest**: I'm transparent about my limitations

How can I assist you today? 🤖
""";

  // স্ট্রিমিং শুরু করার ফাংশন
  void _startStreaming() {
    if (_isStreaming) return;
    
    setState(() {
      _isStreaming = true;
      _currentText = _claudeText;
    });
    
    // ৬ সেকেন্ড পর রিসেট করা
    Timer(const Duration(seconds: 6), () {
      if (mounted) {
        setState(() {
          _isStreaming = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // কন্ট্রোল কার্ড
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.psychology,
                    size: 48,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Claude Style Streaming',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isStreaming ? null : _startStreaming,
                    child: Text(_isStreaming ? 'Streaming...' : 'Start Demo'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // স্ট্রিমিং টেক্সট প্রদর্শনের একালাকা
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: StreamingTextMarkdown.claude(
                  key: ValueKey(_isStreaming),
                  text: _isStreaming ? _currentText : '',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// LaTeX ডেমো পেজ - গাণিতিক সূত্র সহ টেক্সট স্ট্রিমিং
class LaTeXDemoPage extends StatefulWidget {
  final bool isDarkMode; // ডার্ক মোড চেক করার জন্য

  const LaTeXDemoPage({super.key, required this.isDarkMode});

  @override
  State<LaTeXDemoPage> createState() => _LaTeXDemoPageState();
}

class _LaTeXDemoPageState extends State<LaTeXDemoPage> {
  String _currentText = ''; // বর্তমান টেক্সট
  bool _isStreaming = false; // স্ট্রিমিং চলছে কিনা

  // LaTeX সহ গাণিতিক সূত্রের নমুনা টেক্সট
  final String _latexText = """
# Mathematical Expressions with LaTeX

Here are some mathematical formulas rendered with LaTeX:

## Quadratic Formula
The quadratic formula is: \\(x = \\frac{-b \\pm \\sqrt{b^2 - 4ac}}{2a}\\)

## Calculus
The derivative of \\(f(x) = x^2\\) is \\(f'(x) = 2x\\)

## Complex Numbers
Euler's formula: \\(e^{i\\pi} + 1 = 0\\)

## Matrix
\\[
\\begin{pmatrix}
a & b \\\\
c & d
\\end{pmatrix}
\\]

## Summation
\\[
\\sum_{i=1}^{n} i = \\frac{n(n+1)}{2}
\\]

## Integration
\\[
\\int_{0}^{\\infty} e^{-x^2} dx = \\frac{\\sqrt{\\pi}}{2}
\\]

Mathematics is beautiful! 📐
""";

  // স্ট্রিমিং শুরু করার ফাংশন
  void _startStreaming() {
    if (_isStreaming) return;
    
    setState(() {
      _isStreaming = true;
      _currentText = _latexText;
    });
    
    // ৭ সেকেন্ড পর রিসেট করা
    Timer(const Duration(seconds: 7), () {
      if (mounted) {
        setState(() {
          _isStreaming = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // কন্ট্রোল কার্ড
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.functions,
                    size: 48,
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'LaTeX Math Demo',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isStreaming ? null : _startStreaming,
                    child: Text(_isStreaming ? 'Streaming...' : 'Start Demo'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // স্ট্রিমিং টেক্সট প্রদর্শনের একালাকা
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: StreamingTextMarkdown(
                  key: ValueKey(_isStreaming),
                  text: _isStreaming ? _currentText : '',
                  typingSpeed: const Duration(milliseconds: 25),
                  chunkSize: 3,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// কন্ট্রোলার ডেমো পেজ - কাস্টম ইনপুট সহ স্ট্রিমিং
class ControllerDemoPage extends StatefulWidget {
  final bool isDarkMode; // ডার্ক মোড চেক করার জন্য

  const ControllerDemoPage({super.key, required this.isDarkMode});

  @override
  State<ControllerDemoPage> createState() => _ControllerDemoPageState();
}

class _ControllerDemoPageState extends State<ControllerDemoPage> {
  final TextEditingController _inputController = TextEditingController(); // ইনপুট কন্ট্রোলার
  String _currentText = ''; // বর্তমান টেক্সট
  bool _isStreaming = false; // স্ট্রিমিং চলছে কিনা
  int _resetCounter = 0; // রিসেট কাউন্টার

  // কন্ট্রোলার ডেমোর জন্য নমুনা টেক্সট
  final String _controllerText = """
# Custom Input Demo

This demo shows how to stream custom text input.

## Features
- **Custom Input**: Enter your own text to stream
- **Real-time Control**: Start streaming with your text
- **Interactive Demo**: See the effect immediately

## Sample Content

### Code Example
```dart
class StreamingDemo extends StatefulWidget {
  @override
  _StreamingDemoState createState() => _StreamingDemoState();
}

class _StreamingDemoState extends State<StreamingDemo> {
  String currentText = '';
  
  void startStreaming() {
    setState(() {
      currentText = 'Your text here';
    });
  }
}
```

### Benefits
1. **Simple Control**: Easy to implement
2. **Flexible**: Works with any text content
3. **Responsive**: Immediate visual feedback

Try entering your own text below! 🎮
""";

  // কাস্টম টেক্সট স্ট্রিমিং শুরু করার ফাংশন
  void _startCustomStreaming() {
    final text = _inputController.text.trim();
    if (text.isEmpty || _isStreaming) return;
    
    setState(() {
      _isStreaming = true;
      _currentText = text;
      _resetCounter++;
    });
    
    // ৫ সেকেন্ড পর রিসেট করা
    Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isStreaming = false;
        });
      }
    });
  }

  // ডিফল্ট ডেমো শুরু করার ফাংশন
  void _startDefaultDemo() {
    if (_isStreaming) return;
    
    setState(() {
      _isStreaming = true;
      _currentText = _controllerText;
      _resetCounter++;
    });
    
    // ৮ সেকেন্ড পর রিসেট করা
    Timer(const Duration(seconds: 8), () {
      if (mounted) {
        setState(() {
          _isStreaming = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose(); // কন্ট্রোলার ডিসপোজ করা
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // কন্ট্রোল কার্ড
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Icon(
                    Icons.control_camera,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Custom Input Demo',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  // কাস্টম টেক্সট ইনপুট ফিল্ড
                  TextField(
                    controller: _inputController,
                    decoration: const InputDecoration(
                      labelText: 'Enter custom text to stream',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  // কন্ট্রোল বাটন
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: _isStreaming ? null : _startCustomStreaming,
                        child: Text(_isStreaming ? 'Streaming...' : 'Stream Input'),
                      ),
                      ElevatedButton(
                        onPressed: _isStreaming ? null : _startDefaultDemo,
                        child: Text(_isStreaming ? 'Streaming...' : 'Default Demo'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // স্ট্রিমিং টেক্সট প্রদর্শনের একালাকা
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: StreamingTextMarkdown(
                  key: ValueKey(_resetCounter),
                  text: _isStreaming ? _currentText : '',
                  typingSpeed: const Duration(milliseconds: 30),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// কাস্টম সেটিংস পেজ - স্ট্রিমিং এর বিভিন্ন সেটিংস কনফিগার করার জন্য
class CustomSettingsPage extends StatelessWidget {
  // সেটিংস প্রপার্টি
  final bool wordByWord; // শব্দ অনুযায়ী স্ট্রিমিং
  final int chunkSize; // চাঙ্ক সাইজ
  final bool isArabic; // আরবি ভাষার জন্য
  final Duration typingSpeed; // টাইপিং গতি
  final Duration fadeInDuration; // ফেড ইন সময়
  final bool fadeInEnabled; // ফেড ইন চালু/বন্ধ
  final bool markdownEnabled; // মার্কডাউন চালু/বন্ধ
  final Curve fadeInCurve; // ফেড ইন কার্ভ
  final List<MapEntry<String, Curve>> curves; // কার্ভের তালিকা
  final List<MapEntry<String, int>> chunkSizes; // চাঙ্ক সাইজের তালিকা
  final Function({
    bool? wordByWord,
    int? chunkSize,
    bool? isArabic,
    Duration? typingSpeed,
    Duration? fadeInDuration,
    bool? fadeInEnabled,
    bool? markdownEnabled,
    Curve? fadeInCurve,
  }) onUpdateSettings; // সেটিংস আপডেট ফাংশন
  final VoidCallback onStartStreaming; // স্ট্রিমিং শুরু ফাংশন
  final int resetCounter; // রিসেট কাউন্টার
  final bool isDarkMode; // ডার্ক মোড

  const CustomSettingsPage({
    super.key,
    required this.wordByWord,
    required this.chunkSize,
    required this.isArabic,
    required this.typingSpeed,
    required this.fadeInDuration,
    required this.fadeInEnabled,
    required this.markdownEnabled,
    required this.fadeInCurve,
    required this.curves,
    required this.chunkSizes,
    required this.onUpdateSettings,
    required this.onStartStreaming,
    required this.resetCounter,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // সেটিংস কার্ড
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Streaming Settings',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  
                  // শব্দ অনুযায়ী স্ট্রিমিং টগল
                  SwitchListTile(
                    title: const Text('Word by Word'),
                    subtitle: const Text('Stream word by word instead of character by character'),
                    value: wordByWord,
                    onChanged: (value) => onUpdateSettings(wordByWord: value),
                  ),
                  
                  // চাঙ্ক সাইজ সিলেকশন
                  ListTile(
                    title: const Text('Chunk Size'),
                    subtitle: Text('Current: $chunkSize'),
                    trailing: DropdownButton<int>(
                      value: chunkSize,
                      items: chunkSizes.map((entry) {
                        return DropdownMenuItem<int>(
                          value: entry.value,
                          child: Text(entry.key),
                        );
                      }).toList(),
                      onChanged: (value) => onUpdateSettings(chunkSize: value),
                    ),
                  ),
                  
                  // টাইপিং গতি সেটিং
                  ListTile(
                    title: const Text('Typing Speed'),
                    subtitle: Text('${typingSpeed.inMilliseconds}ms'),
                  ),
                  Slider(
                    value: typingSpeed.inMilliseconds.toDouble(),
                    min: 10,
                    max: 200,
                    divisions: 19,
                    onChanged: (value) => onUpdateSettings(
                      typingSpeed: Duration(milliseconds: value.round()),
                    ),
                  ),
                  
                  // ফেড ইন অ্যানিমেশন টগল
                  SwitchListTile(
                    title: const Text('Fade In Animation'),
                    subtitle: const Text('Enable fade in effect for new text'),
                    value: fadeInEnabled,
                    onChanged: (value) => onUpdateSettings(fadeInEnabled: value),
                  ),
                  
                  // ফেড ইন সেটিংস (যদি চালু থাকে)
                  if (fadeInEnabled) ...[
                    ListTile(
                      title: const Text('Fade In Duration'),
                      subtitle: Text('${fadeInDuration.inMilliseconds}ms'),
                    ),
                    Slider(
                      value: fadeInDuration.inMilliseconds.toDouble(),
                      min: 50,
                      max: 500,
                      divisions: 9,
                      onChanged: (value) => onUpdateSettings(
                        fadeInDuration: Duration(milliseconds: value.round()),
                      ),
                    ),
                    
                    // ফেড ইন কার্ভ সিলেকশন
                    ListTile(
                      title: const Text('Fade In Curve'),
                      subtitle: Text(curves.firstWhere((c) => c.value == fadeInCurve).key),
                      trailing: DropdownButton<Curve>(
                        value: fadeInCurve,
                        items: curves.map((entry) {
                          return DropdownMenuItem<Curve>(
                            value: entry.value,
                            child: Text(entry.key),
                          );
                        }).toList(),
                        onChanged: (value) => onUpdateSettings(fadeInCurve: value),
                      ),
                    ),
                  ],
                  
                  // মার্কডাউন টগল
                  SwitchListTile(
                    title: const Text('Markdown Enabled'),
                    subtitle: const Text('Render markdown formatting'),
                    value: markdownEnabled,
                    onChanged: (value) => onUpdateSettings(markdownEnabled: value),
                  ),
                  
                  const SizedBox(height: 16),
                  // টেস্ট বাটন
                  ElevatedButton(
                    onPressed: onStartStreaming,
                    child: const Text('Test Settings'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          // প্রিভিউ কার্ড
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Preview',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  // প্রিভিউ এডাকা
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: StreamingTextMarkdown(
                        key: ValueKey(resetCounter),
                        text: _getSampleText(),
                        typingSpeed: typingSpeed,
                        fadeInDuration: fadeInDuration,
                        fadeInEnabled: fadeInEnabled,
                        markdownEnabled: markdownEnabled,
                        fadeInCurve: fadeInCurve,
                        chunkSize: chunkSize,
                        wordByWord: wordByWord,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // নমুনা টেক্সট জেনারেট করার ফাংশন
  String _getSampleText() {
    return "# Sample Text\n\nThis is a **sample** text with *markdown* formatting. It demonstrates the streaming effect with your current settings.\n\n- List item 1\n- List item 2\n\n`Code example`";
  }
}