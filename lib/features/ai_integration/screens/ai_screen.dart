import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chat_gpt_sdk/chat_gpt_sdk.dart';
import 'package:bangla_ai_calculator/shared/widgets/app_drawer.dart';
import 'package:bangla_ai_calculator/core/providers/language_provider.dart';
import 'package:bangla_ai_calculator/core/providers/navigation_provider.dart';
import 'package:bangla_ai_calculator/core/routes/app_routes.dart';
import 'package:bangla_ai_calculator/utils/services/ai_service.dart';

class AIScreen extends StatefulWidget {
  const AIScreen({super.key});

  @override
  State<AIScreen> createState() => _AIScreenState();
}

class _AIScreenState extends State<AIScreen> {
  final TextEditingController _queryController = TextEditingController();
  final TextEditingController _txtWord = TextEditingController();
  final List<Map<String, String>> _chatHistory = [];
  bool _isLoading = false;
  late final AIService _aiService;
  late OpenAI openAI;
  Future<CompleteResponse?>? _translateFuture;

  @override
  void initState() {
    super.initState();
    _aiService = AIService();
    _initializeOpenAI();
  }

  void _initializeOpenAI() async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('openai_api_key') ?? '';

    if (apiKey.isNotEmpty) {
      openAI = OpenAI.instance.build(
        token: apiKey,
        baseOption: HttpSetup(
          receiveTimeout: const Duration(seconds: 20),
          connectTimeout: const Duration(seconds: 20),
        ),
        enableLog: true,
      );
    }
  }

  @override
  void dispose() {
    _queryController.dispose();
    _txtWord.dispose();
    super.dispose();
  }

  // Updated for chat_gpt_sdk ^3.1.5
  void _translateEngToBangla() {
    if (_txtWord.text.trim().isEmpty) return;

    final request = CompleteText(
      prompt: "Translate this English text to Bangla: ${_txtWord.text}",
      maxTokens: 200,
      model: ModelFromValue(model: kGpt3TurboInstruct),
    );

    setState(() {
      _translateFuture = openAI.onCompletion(request: request);
    });
  }

  void _sendQuery() async {
    if (_queryController.text.trim().isEmpty) return;

    final userQuery = _queryController.text.trim();
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla;

    setState(() {
      _chatHistory.add({'role': 'user', 'content': userQuery});
      _isLoading = true;
    });

    _queryController.clear();

    try {
      String response;
      if (!_aiService.isConfigured) {
        response = _generateDummyResponse(userQuery, isBangla);
      } else {
        if (userQuery.contains('math') || userQuery.contains('গণিত')) {
          response = await _aiService.solveMathProblem(userQuery, isBangla: isBangla);
        } else {
          response = await _aiService.sendMessage(userQuery, isBangla: isBangla);
        }
      }

      setState(() {
        _chatHistory.add({'role': 'ai', 'content': response});
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _chatHistory.add({
          'role': 'ai',
          'content': isBangla
              ? 'দুঃখিত, একটি ত্রুটি ঘটেছে। পরে আবার চেষ্টা করুন।'
              : 'Sorry, an error occurred. Please try again later.',
        });
        _isLoading = false;
      });
    }
  }

  String _generateDummyResponse(String query, bool isBangla) {
    if (query.contains('গণিত') || query.contains('math')) {
      return isBangla
          ? 'আমি গণিতের সমস্যা সমাধানে সাহায্য করতে পারি।'
          : 'I can help you solve math problems.';
    } else {
      return isBangla
          ? 'আমি আপনার প্রশ্নটি বুঝতে পারিনি।'
          : 'I couldn’t understand your question.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isBangla = languageProvider.isBangla;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
      navigationProvider.updateRoute(AppRoutes.ai);
    });

    return WillPopScope(
      onWillPop: () async {
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
          return false;
        } else {
          Navigator.pushReplacementNamed(context, AppRoutes.calculator);
          return false;
        }
      },
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: Text(isBangla ? 'এআই সহায়ক BAC' : 'AI Assistant'),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios),
              onPressed: () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  Navigator.pushReplacementNamed(context, AppRoutes.calculator);
                }
              },
            ),
            actions: [
              Builder(
                builder: (context) => IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                ),
              ),
            ],
            bottom: TabBar(
              tabs: [
                Tab(icon: const Icon(Icons.chat), text: isBangla ? 'চ্যাট' : 'Chat'),
                Tab(icon: const Icon(Icons.translate), text: isBangla ? 'অনুবাদ' : 'Translation'),
              ],
            ),
          ),
          endDrawer: const AppDrawer(),
          body: TabBarView(
            children: [
              _buildChatTab(isBangla),
              _buildTranslationTab(isBangla),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatTab(bool isBangla) {
    return Column(
      children: [
        Expanded(
          child: _chatHistory.isEmpty
              ? _buildWelcomeMessage()
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _chatHistory.length,
            itemBuilder: (context, index) {
              final chat = _chatHistory[index];
              final isUser = chat['role'] == 'user';
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    chat['content'] ?? '',
                    style: TextStyle(
                      color: isUser
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _queryController,
                  decoration: InputDecoration(
                    hintText: isBangla ? 'আপনার প্রশ্ন লিখুন...' : 'Type your question...',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  onSubmitted: (_) => _sendQuery(),
                ),
              ),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: IconButton(
                  icon: const Icon(Icons.send, color: Colors.white),
                  onPressed: _isLoading ? null : _sendQuery,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTranslationTab(bool isBangla) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(
            isBangla ? 'ইংরেজি থেকে বাংলা অনুবাদ' : 'English to Bangla Translation',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _txtWord,
            decoration: InputDecoration(
              hintText: isBangla ? 'ইংরেজি টেক্সট লিখুন...' : 'Enter English text...',
              border: const OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          FutureBuilder<CompleteResponse?>(
            future: _translateFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const CircularProgressIndicator();
              }
              final text = snapshot.data?.choices.last.text ??
                  (isBangla ? 'অনুবাদ এখানে দেখাবে...' : 'Translation will appear here...');
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(text),
              );
            },
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _translateEngToBangla,
            icon: const Icon(Icons.translate),
            label: Text(isBangla ? 'অনুবাদ করুন' : 'Translate'),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeMessage() {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final bool isBangla = languageProvider.isBangla;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.smart_toy,
              size: 64, color: Theme.of(context).colorScheme.primary.withOpacity(0.5)),
          const SizedBox(height: 16),
          Text(isBangla ? 'এআই সহায়তা' : 'AI Assistant',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            isBangla
                ? 'আপনার প্রশ্ন জিজ্ঞাসা করুন বা গণিত সাহায্য চান।'
                : 'Ask questions or get math help.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
