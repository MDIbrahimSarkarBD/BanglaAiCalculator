import 'dart:convert';

import 'package:bangla_ai_calculator/utils/helpers/localization_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/backup_db_helper.dart';
import '../../../models/backup_model.dart';
import '../models/calculation_history.dart';
import '../../../core/providers/history_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/routes/app_routes.dart';
import 'package:bangla_ai_calculator/shared/widgets/app_drawer.dart';
import 'package:bangla_ai_calculator/shared/widgets/app_bottom_navigation.dart';
import 'package:bangla_ai_calculator/shared/widgets/back_navigation_handler.dart';
import 'package:bangla_ai_calculator/features/calculator/screens/calculator_screen.dart';
import 'package:intl/intl.dart';
import 'package:bangla_ai_calculator/utils/helpers/sound_manager.dart';

/// হিস্টোরি স্ক্রিন - ব্যবহারকারীর গণনার ইতিহাস দেখায়।
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _selectedReminderDate;
  TimeOfDay? _selectedReminderTime;
  bool _isAlarmEnabled = false;
  DateTime? _selectedAlarmDate;
  TimeOfDay? _selectedAlarmTime;
  String? _selectedAlarmSoundPath;

  // final Map<int, GlobalKey> _itemKeys = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arguments = ModalRoute.of(context)?.settings.arguments;
    debugPrint("arguments: $arguments");
    if (arguments is String) {
      final timestamp = int.tryParse(arguments);
      if (timestamp != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          final historyProvider =
              Provider.of<HistoryProvider>(context, listen: false);
          await historyProvider.activateReminder(arguments);

          // _scrollToItem(timestamp);
        });
      }
    }
  }

  /// নির্দিষ্ট আইটেমে স্ক্রোল করার ফাংশন
  // void _scrollToItem(int timestamp) {
  //   final key = _itemKeys[timestamp];
  //   if (key != null && key.currentContext != null) {
  //     Scrollable.ensureVisible(
  //       key.currentContext!,
  //       duration: const Duration(milliseconds: 500),
  //       curve: Curves.easeInOut,
  //       alignment: 0.1,
  //     );
  //   }
  // }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isBangla = languageProvider.isBangla;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigationProvider =
          Provider.of<NavigationProvider>(context, listen: false);
      navigationProvider.updateRoute(AppRoutes.history);
    });

    return BackNavigationHandler(
      isMainScreen: true,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isBangla ? 'হিস্টোরি' : 'History'),
          // এই অংশটি যোগ করুন
          actions: [
            IconButton(
              // margin right 8 mustbe use margin

              style: IconButton.styleFrom(
                padding: const EdgeInsets.only(right: 12.0), // ডানে প্যাডিং
              ),
              icon: const Icon(Icons.language,),
              tooltip: isBangla ? 'Change to English' : 'বাংলায় পরিবর্তন করুন',
              onPressed: () {
                // LanguageProvider-কে কল করে ভাষা পরিবর্তন করুন
                Provider.of<LanguageProvider>(context, listen: false).toggleLanguage();
              },
            ),
          ],
          // AppBar-এর বাকি অংশ অপরিবর্তিত থাকবে
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              Tab(text: isBangla ? 'আজকে' : 'Today'),
              Tab(text: isBangla ? 'এই সপ্তাহ' : 'This Week'),
              Tab(text: isBangla ? 'এই মাস' : 'This Month'),
              Tab(text: isBangla ? 'বুকমার্ক' : 'Bookmarks'),
            ],
          ),
        ),
        drawer: const AppDrawer(),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 1),
        body: Consumer<HistoryProvider>(
          builder: (context, historyProvider, child) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildHistoryList(historyProvider.getTodayEntries(), isBangla),
                _buildHistoryList(
                    historyProvider.getThisWeekEntries(), isBangla),
                _buildHistoryList(
                    historyProvider.getThisMonthEntries(), isBangla),
                _buildHistoryList(
                    historyProvider.getBookmarkedEntries(), isBangla),
              ],
            );
          },
        ),
        floatingActionButton: Consumer<HistoryProvider>(
          builder: (context, historyProvider, child) {
            final hasEntries = historyProvider.entries.isNotEmpty;
            return hasEntries
                ? FloatingActionButton(
                    onPressed: () => _showClearHistoryDialog(
                        context, historyProvider, isBangla),
                    child: const Icon(Icons.delete_sweep),
                  )
                : const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  /// একটি ইতিহাস আইটেম থেকে ব্যাকআপ তৈরি করে
  Future<void> _generateBackupFromHistory(
      CalculationEntry entry, bool isBangla) async {
    if (entry.isBackedUp && !entry.needsSync) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isBangla
              ? 'এই আইটেমটি ইতোমধ্যে ব্যাকআপ করা আছে'
              : 'This item is already backed up'),
          backgroundColor: Colors.blueAccent,
        ),
      );
      return;
    }
    try {
      // ১. CalculationEntry থেকে ডেটা ম্যাপ তৈরি করা
      final dataMap = {
        'expression': entry.expression,
        'result': entry.result,
        'note': entry.note,
        'name': entry.name,
        'isBookmarked': entry.isBookmarked,
        'timestamp': entry.timestamp.toIso8601String(),
      };

      // ২. একটি সংক্ষিপ্ত টাইটেল তৈরি করা
      String title = entry.name ?? entry.expression;
      if (title.length > 30) {
        title = '${title.substring(0, 27)}...';
      }

      // ৩. একটি নতুন Backup অবজেক্ট তৈরি করা
      final newBackup = Backup(
        title: title,
        feature: 'Calculator', // এই ইতিহাস 'Calculator' ফিচারের অংশ
        category: 'History', // ক্যাটাগরি হিসেবে 'History' ব্যবহার করা হলো
        data: jsonEncode(dataMap), // ডেটা ম্যাপকে JSON স্ট্রিং-এ রূপান্তর করা
        createdAt: DateTime.now(), // বর্তমান সময়কে তৈরির তারিখ হিসেবে সেট করা
      );

      // ৪. BackupDBHelper ব্যবহার করে ডেটাবেসে সংরক্ষণ করা
      await BackupDBHelper.instance.insertBackup(newBackup);

      // ৫. ব্যবহারকারীকে সফল বার্তা দেখানো
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isBangla
                ? 'হিস্টোরি সফলভাবে ব্যাকআপ করা হয়েছে'
                : 'History item backed up successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      // ৬. কোনো সমস্যা হলে ত্রুটি বার্তা দেখানো
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isBangla
                ? 'ব্যাকআপ তৈরিতে ব্যর্থ: $e'
                : 'Failed to create backup: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
  // ==========================================================

  // নতুন ফাংশন: ব্যাকআপ বাটনের মূল লজিক পরিচালনা করে
  Future<void> _handleBackupAction(
      CalculationEntry entry, bool isBangla) async {
    // এখানে আপনি নতুন ব্যাকআপ তৈরি বা বিদ্যমান ব্যাকআপ আপডেট করার লজিক যোগ করতে পারেন।
    // আপাতত, আমরা সবসময় নতুন ব্যাকআপ তৈরি করব এবং স্ট্যাটাস রিসেট করব।
    await _generateBackupFromHistory(entry, isBangla);
  }

  /// হিস্টোরি তালিকা তৈরি করে
  Widget _buildHistoryList(List<CalculationEntry> entries, bool isBangla) {

    if (entries.isEmpty) {
      return Center(
        child: Text(isBangla ? 'কোন হিস্টোরি নেই' : 'No history available'),
      );
    }

    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final cardColor = entry.reminderTriggered
            ? Theme.of(context).colorScheme.primary.withOpacity(0.2)
            : null;

        final localizedExpression = isBangla
            ? LocalizationHelper.convertToBanglaDigits(entry.expression)
            : entry.expression;

        final localizedResult = isBangla
            ? LocalizationHelper.convertToBanglaDigits(entry.result)
            : entry.result;

        return Card(
          key: ObjectKey(entry.timestamp.millisecondsSinceEpoch.toString() + isBangla.toString()),
          color: cardColor,
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ExpansionTile(
            leading: IconButton(
              icon: Icon(
                entry.isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: entry.isBookmarked ? Colors.amber.shade700 : null,
              ),
              onPressed: () =>
                  Provider.of<HistoryProvider>(context, listen: false)
                      .toggleBookmark(entry),
            ),
            title: Text(
              entry.name ?? localizedExpression,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBangla
                      ? 'ফলাফল: $localizedResult'
                      : 'Result: $localizedResult',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (entry.note != null && entry.note!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      entry.note!,
                      maxLines: 2, // Changed from 1 to 2
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                  ),
                if (entry.reminderTime != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Icon(Icons.alarm,
                            size: 16,
                            color: entry.reminderTriggered
                                ? Colors.green
                                : Colors.red.shade600),
                        const SizedBox(width: 4),
                        Expanded(
                          child: _buildReminderCountdown(entry, isBangla),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            trailing: Text(
              entry.formattedDate,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
            children: [
              if (entry.note != null && entry.note!.isNotEmpty)
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.note, size: 16),
                      const SizedBox(width: 8),
                      Expanded(child: Text(entry.note!))
                    ],
                  ),
                ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // ... (নোট এবং অন্যান্য UI)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildActionButton(
                              icon: Icons.calculate,
                              label: isBangla ? 'পুনরায় ব্যবহার' : 'Reuse',
                              onPressed: () => _reuseCalculation(entry)),
                          _buildActionButton(
                              icon: Icons.edit,
                              label: isBangla ? 'সম্পাদনা' : 'Edit',
                              onPressed: () =>
                                  _showEditDialog(entry, isBangla)),
                          // ============= "Backup" বাটন সম্পূর্ণ নতুন লজিক দিয়ে আপডেট করুন =============
                          _buildActionButton(
                            // সিঙ্কের প্রয়োজনীয়তা আছে কি না তার উপর ভিত্তি করে আইকন পরিবর্তন
                            icon:  Icons.backup,
                            label: isBangla ? 'ব্যাকআপ' : 'Backup',
                            // সিঙ্কের প্রয়োজনীয়তা থাকলে আইকন হলুদ, ব্যাকআপ করা থাকলে সবুজ
                            color:  Colors.orange,
                            onPressed: () => _handleBackupAction(
                                entry, isBangla), // নতুন ফাংশন কল
                          ),
                          // =====================================================================
                          _buildActionButton(
                              icon: Icons.alarm,
                              label: isBangla ? 'রিমাইন্ডার' : 'Reminder',
                              onPressed: () =>
                                  _showReminderAndAlarmDialog(entry, isBangla)),
                          _buildActionButton(
                              icon: Icons.delete,
                              label: isBangla ? 'মুছুন' : 'Delete',
                              onPressed: () => _deleteEntry(entry, isBangla)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// হিস্টোরি মুছে ফেলার জন্য ডায়ালগ দেখায়
  void _showClearHistoryDialog(
      BuildContext context, HistoryProvider provider, bool isBangla) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isBangla ? 'হিস্টোরি মুছুন' : 'Clear History'),
        content: Text(isBangla
            ? 'আপনি কি সমস্ত হিস্টোরি মুছে ফেলতে চান?'
            : 'Do you want to clear all history?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isBangla ? 'না' : 'No')),
          TextButton(
            onPressed: () async {
              await provider.clearHistory();
              Navigator.pop(context);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(isBangla
                          ? 'সমস্ত হিস্টোরি মুছে ফেলা হয়েছে'
                          : 'All history cleared'),
                      backgroundColor: Colors.green),
                );
              }
            },
            child: Text(isBangla ? 'হ্যাঁ' : 'Yes'),
          ),
        ],
      ),
    );
  }

  /// অ্যাকশন বাটন তৈরি করে
  Widget _buildActionButton(
      {required IconData icon,
      required String label,
      Color? color,
      required VoidCallback onPressed}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 6),
            Text(label, style: TextStyle(fontSize: 12, color: color)),
          ],
        ),
      ),
    );
  }

  /// ক্যালকুলেশন পুনরায় ব্যবহার করার জন্য
  void _reuseCalculation(CalculationEntry entry) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
          builder: (context) =>
              CalculatorScreen(initialExpression: entry.expression)),
      (route) => route.isFirst,
    );
  }

  /// এন্ট্রি সম্পাদনা করার জন্য ডায়ালগ দেখায়
  Future<void> _showEditDialog(CalculationEntry entry, bool isBangla) async {
    _nameController.text = entry.name ?? '';
    _noteController.text = entry.note ?? '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isBangla ? 'সম্পাদনা করুন' : 'Edit Entry'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                  controller: _nameController,
                  decoration:
                      InputDecoration(labelText: isBangla ? 'নাম' : 'Name')),
              const SizedBox(height: 16),
              TextField(
                  controller: _noteController,
                  decoration:
                      InputDecoration(labelText: isBangla ? 'নোট' : 'Note'),
                  maxLines: 3),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isBangla ? 'বাতিল' : 'Cancel')),
          TextButton(
            onPressed: () async {
              final provider =
                  Provider.of<HistoryProvider>(context, listen: false);
              if (_nameController.text.isNotEmpty)
                provider.updateEntryName(entry, _nameController.text, isBangla);

              await Provider.of<HistoryProvider>(context, listen: false)
                  .updateEntry(entry.copyWith(
                needsSync: entry.isBackedUp ? true : entry.needsSync,
              ));

              if (_noteController.text.isNotEmpty)
                provider.updateEntryNote(entry, _noteController.text, isBangla);
              await Provider.of<HistoryProvider>(context, listen: false)
                  .updateEntry(entry.copyWith(
                needsSync: entry.isBackedUp ? true : entry.needsSync,
              ));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(isBangla
                      ? 'সফলভাবে আপডেট করা হয়েছে'
                      : 'Entry updated successfully'),
                  backgroundColor: Colors.green));
            },
            child: Text(isBangla ? 'সংরক্ষণ' : 'Save'),
          ),
        ],
      ),
    );
  }

  /// রিমাইন্ডার এবং অ্যালার্ম সেট করার জন্য ডায়ালগ দেখায়
  void _showReminderAndAlarmDialog(CalculationEntry entry, bool isBangla) {
    _selectedReminderDate = entry.reminderTime;
    _selectedReminderTime = entry.reminderTime != null
        ? TimeOfDay.fromDateTime(entry.reminderTime!)
        : null;
    _isAlarmEnabled = entry.isAlarmEnabled;
    _selectedAlarmDate = entry.alarmTime;
    _selectedAlarmTime = entry.alarmTime != null
        ? TimeOfDay.fromDateTime(entry.alarmTime!)
        : null;
    _selectedAlarmSoundPath =
        entry.alarmSoundPath ?? SoundManager.availableSounds.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateInDialog) {
          return AlertDialog(
            title:
                Text(isBangla ? 'রিমাইন্ডার ও অ্যালার্ম' : 'Reminder & Alarm'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(isBangla ? 'রিমাইন্ডার' : 'Reminder',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: Text(isBangla ? 'তারিখ' : 'Date'),
                    subtitle: Text(_selectedReminderDate != null
                        ? DateFormat('yyyy-MM-dd')
                            .format(_selectedReminderDate!)
                        : (isBangla ? 'নির্ধারণ করা হয়নি' : 'Not set')),
                    onTap: () async {
                      final date = await showDatePicker(
                          context: context,
                          initialDate: _selectedReminderDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate:
                              DateTime.now().add(const Duration(days: 365)));
                      if (date != null) {
                        setStateInDialog(() {
                          final time = _selectedReminderTime ?? TimeOfDay.now();
                          _selectedReminderDate = DateTime(date.year,
                              date.month, date.day, time.hour, time.minute);
                        });
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.access_time),
                    title: Text(isBangla ? 'সময়' : 'Time'),
                    subtitle: Text(_selectedReminderTime != null
                        ? _selectedReminderTime!.format(context)
                        : (isBangla ? 'নির্ধারণ করা হয়নি' : 'Not set')),
                    onTap: () async {
                      final time = await showTimePicker(
                          context: context,
                          initialTime:
                              _selectedReminderTime ?? TimeOfDay.now());
                      if (time != null) {
                        setStateInDialog(() {
                          _selectedReminderTime = time;
                          final date = _selectedReminderDate ?? DateTime.now();
                          _selectedReminderDate = DateTime(date.year,
                              date.month, date.day, time.hour, time.minute);
                        });
                      }
                    },
                  ),
                  if (entry.reminderTime != null)
                    TextButton.icon(
                      icon: const Icon(Icons.clear),
                      label: Text(
                          isBangla ? 'রিমাইন্ডার মুছুন' : 'Clear Reminder'),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      onPressed: () {
                        Provider.of<HistoryProvider>(context, listen: false)
                            .clearReminder(entry);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(isBangla
                                ? 'রিমাইন্ডার মুছে ফেলা হয়েছে'
                                : 'Reminder cleared'),
                            backgroundColor: Colors.orange));
                      },
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(isBangla ? 'বাতিল' : 'Cancel')),
              TextButton(
                onPressed: () {
                  if (_selectedReminderDate != null) {
                    Provider.of<HistoryProvider>(context, listen: false)
                        .setReminder(entry, _selectedReminderDate!);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(isBangla
                            ? 'রিমাইন্ডার সেট করা হয়েছে'
                            : 'Reminder set successfully'),
                        backgroundColor: Colors.green));
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(isBangla
                            ? 'অনুগ্রহ করে তারিখ এবং সময় নির্ধারণ করুন'
                            : 'Please set a date and time'),
                        backgroundColor: Colors.red));
                  }
                },
                child: Text(isBangla ? 'সংরক্ষণ' : 'Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  /// এন্ট্রি মুছে ফেলার জন্য ডায়ালগ দেখায়
  void _deleteEntry(CalculationEntry entry, bool isBangla) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isBangla ? 'নিশ্চিত করুন' : 'Confirm Deletion'),
        content: Text(isBangla
            ? 'আপনি কি এই এন্ট্রিটি মুছে ফেলতে চান?'
            : 'Do you want to delete this entry?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isBangla ? 'না' : 'No')),
          TextButton(
            onPressed: () async {
              await Provider.of<HistoryProvider>(context, listen: false)
                  .removeEntry(entry);
              Navigator.pop(context);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text(isBangla
                          ? 'এন্ট্রি মুছে ফেলা হয়েছে'
                          : 'Entry deleted'),
                      backgroundColor: Colors.red),
                );
              }
            },
            child: Text(isBangla ? 'হ্যাঁ' : 'Yes'),
          ),
        ],
      ),
    );
  }
}

/// রিমাইন্ডার কাউন্টডাউন তৈরি করে
Widget _buildReminderCountdown(CalculationEntry entry, bool isBangla) {
  if (entry.reminderTime == null) return const SizedBox.shrink();

  return StreamBuilder(
    stream: Stream.periodic(const Duration(seconds: 1))
        .takeWhile((_) => DateTime.now().isBefore(entry.reminderTime!)),
    builder: (context, snapshot) {
      final difference = entry.reminderTime!.difference(DateTime.now());

      if (difference.isNegative) {
        return Text(
          isBangla ? 'সময় পার হয়ে গেছে' : 'Time has passed!',
          style: TextStyle(
              fontSize: 12,
              color:
                  entry.reminderTriggered ? Colors.green : Colors.red.shade800),
        );
      }

      String countdown = '';
      if (difference.inDays > 0) countdown += '${difference.inDays}d ';
      if (difference.inHours.remainder(24) > 0)
        countdown += '${difference.inHours.remainder(24)}h ';
      if (difference.inMinutes.remainder(60) > 0)
        countdown += '${difference.inMinutes.remainder(60)}m ';
      countdown += '${difference.inSeconds.remainder(60)}s';

      return Text(
        isBangla ? '$countdown বাকি' : '$countdown remaining',
        style: const TextStyle(fontSize: 12, color: Colors.blueAccent),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    },
  );
}
