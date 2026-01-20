
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/web_reminder_model.dart';
import '../../../core/providers/web_reminder_provider.dart';

class WebReminderScreen extends StatefulWidget {
  const WebReminderScreen({super.key});

  @override
  State<WebReminderScreen> createState() => _WebReminderScreenState();
}

class _WebReminderScreenState extends State<WebReminderScreen> {
  final _urlController = TextEditingController();
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _urlController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _showAddReminderDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('নতুন রিমাইন্ডার যোগ করুন'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _urlController,
                decoration: const InputDecoration(labelText: 'ওয়েবসাইট URL'),
                keyboardType: TextInputType.url,
              ),
              TextField(
                controller: _notesController,
                decoration: const InputDecoration(labelText: 'নোট (ঐচ্ছিক)'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('বাতিল'),
            ),
            ElevatedButton(
              onPressed: _addReminder,
              child: const Text('সেভ'),
            ),
          ],
        );
      },
    );
  }

  void _addReminder() {
    if (_urlController.text.isEmpty) {
      return;
    }

    final newReminder = WebReminder(
      id: const Uuid().v4(),
      url: _urlController.text,
      notes: _notesController.text,
      createdAt: DateTime.now(),
    );

    Provider.of<WebReminderProvider>(context, listen: false).addReminder(newReminder);

    _urlController.clear();
    _notesController.clear();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ওয়েব রিমাইন্ডার'),
      ),
      body: Consumer<WebReminderProvider>(
        builder: (context, provider, child) {
          if (provider.reminders.isEmpty) {
            return const Center(child: Text('কোনো রিমাইন্ডার পাওয়া যায়নি।'));
          }

          return ListView.builder(
            itemCount: provider.reminders.length,
            itemBuilder: (context, index) {
              final reminder = provider.reminders[index];
              return ListTile(
                title: Text(reminder.url),
                subtitle: reminder.notes.isNotEmpty
                    ? Text(reminder.notes)
                    : null,
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    Provider.of<WebReminderProvider>(context, listen: false).deleteReminder(reminder.id!);
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddReminderDialog,
        tooltip: 'নতুন রিমাইন্ডার',
        child: const Icon(Icons.add),
      ),
    );
  }
}
