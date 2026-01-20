
import 'package:flutter/material.dart';
import '../../features/web_reminders/models/web_reminder_model.dart';
import '../../utils/services/database_helper.dart';

class WebReminderProvider with ChangeNotifier {
  List<WebReminder> _reminders = [];
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<WebReminder> get reminders => _reminders;

  WebReminderProvider() {
    loadRemindersFromDb();
  }

  Future<void> loadRemindersFromDb() async {
    _reminders = await _dbHelper.getWebReminders();
    notifyListeners();
  }

  Future<void> addReminder(WebReminder reminder) async {
    await _dbHelper.insertWebReminder(reminder.toMap());
    _reminders.add(reminder);
    notifyListeners();
  }

  Future<void> deleteReminder(String id) async {
    await _dbHelper.deleteWebReminder(id);
    _reminders.removeWhere((reminder) => reminder.id == id);
    notifyListeners();
  }
}
