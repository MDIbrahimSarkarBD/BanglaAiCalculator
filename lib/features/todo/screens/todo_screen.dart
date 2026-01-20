import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/providers/todo_provider.dart';
import '../../../core/providers/language_provider.dart';
import '../../../core/providers/navigation_provider.dart';
import '../../../core/routes/app_routes.dart';
import '../models/todo_item.dart';
import '../../../shared/widgets/app_drawer.dart';
import '../../../shared/widgets/app_bottom_navigation.dart';
import '../../../shared/widgets/back_navigation_handler.dart';

// টুডু স্ক্রিন - কাজের তালিকা ব্যবস্থাপনার জন্য
class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  // টেক্সট ইনপুট কন্ট্রোলার - টাইটেল এবং বিবরণের জন্য
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // _loadDummyData(); // ডেমো ডেটা লোড করা
    Provider.of<TodoProvider>(context, listen: false).loadAndSeedDatabase();
  }

  // ✨ Renamed and updated the function
  void _loadDummyDataIfNeeded() async {
    final prefs = await SharedPreferences.getInstance();
    final bool isFirstRun = prefs.getBool('isFirstRun') ?? true;

    if (isFirstRun) {
      final todoProvider = Provider.of<TodoProvider>(context, listen: false);

      // Add your dummy data here
      todoProvider.addTodo(
        TodoItem(id: '1', title: 'গণিতের হোমওয়ার্ক', createdAt: DateTime.now()),
      );
      todoProvider.addTodo(
        TodoItem(id: '2', title: 'বাজার করা', createdAt: DateTime.now()),
      );

      // Set the flag to false so this code never runs again
      await prefs.setBool('isFirstRun', false);
    }
  }

  // ডেমো ডেটা লোড করার ফাংশন
  void _loadDummyData() {
    // যদি তালিকা খালি থাকে তাহলে কিছু ডেমো ডেটা যোগ করা
    final todoProvider = Provider.of<TodoProvider>(context, listen: false);
    if (todoProvider.todos.isEmpty) {
      todoProvider.addTodo(
        TodoItem(
          id: '1',
          title: 'গণিতের হোমওয়ার্ক',
          description: 'পৃষ্ঠা ১০-১৫ সমাধান করতে হবে',
          isCompleted: false,
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );
      todoProvider.addTodo(
        TodoItem(
          id: '2',
          title: 'বাজার করা',
          description: 'চাল, ডাল, তেল কিনতে হবে',
          isCompleted: true,
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
      );
    }
  }

  @override
  void dispose() {
    // কন্ট্রোলার মেমোরি পরিষ্কার করা
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // নতুন টুডু যোগ করার ফাংশন
  void _addTodo() async {
    if (_titleController.text.trim().isEmpty) return;

    final todoProvider = Provider.of<TodoProvider>(context, listen: false);
    await todoProvider.addTodo(
      TodoItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isNotEmpty
            ? _descriptionController.text.trim()
            : null,
        createdAt: DateTime.now(),
      ),
    );
    
    // ইনপুট ফিল্ড পরিষ্কার করা
    _titleController.clear();
    _descriptionController.clear();
    if (mounted) Navigator.pop(context);
  }

  // টুডু স্ট্যাটাস টগল করার ফাংশন
  void _toggleTodoStatus(String id) async {
    final todoProvider = Provider.of<TodoProvider>(context, listen: false);
    await todoProvider.toggleTodoStatus(id);
  }

  // টুডু ডিলিট করার ফাংশন
  void _deleteTodo(String id) async {
    final todoProvider = Provider.of<TodoProvider>(context, listen: false);
    await todoProvider.deleteTodo(id);
  }

  // নতুন টুডু যোগ করার ডায়ালগ দেখানোর ফাংশন
  void _showAddTodoDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('নতুন টাস্ক যোগ করুন'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // টাইটেল ইনপুট ফিল্ড
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'টাইটেল',
                hintText: 'টাস্কের নাম লিখুন',
              ),
            ),
            const SizedBox(height: 16),
            // বিবরণ ইনপুট ফিল্ড
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'বিবরণ (ঐচ্ছিক)',
                hintText: 'টাস্কের বিবরণ লিখুন',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          // বাতিল বাটন
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('বাতিল'),
          ),
          // যোগ করুন বাটন
          ElevatedButton(
            onPressed: _addTodo,
            child: const Text('যোগ করুন'),
          ),
        ],
      ),
    );
  }

  // Google Drive এর সাথে সিঙ্ক করার ফাংশন
  void _syncWithGoogleDrive() async {
    final todoProvider = Provider.of<TodoProvider>(context, listen: false);
    final success = await todoProvider.syncWithGoogleDrive();
    if (!mounted) return;

    final error = todoProvider.lastError;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success 
            ? 'Google Drive সিঙ্ক সম্পন্ন হয়েছে'
            : error ?? 'Google Drive সিঙ্ক ব্যর্থ হয়েছে'
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // খালি অবস্থার UI তৈরি করার ফাংশন
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // খালি অবস্থার আইকন
          Icon(
            Icons.check_circle_outline,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withAlpha((255 * 0.5).round()),
          ),
          const SizedBox(height: 16),
          // খালি অবস্থার টাইটেল
          Text(
            'কোন টাস্ক নেই',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          // খালি অবস্থার বর্ণনা
          const Text(
            'নতুন টাস্ক যোগ করতে নিচের বাটনে ক্লিক করুন',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          // নতুন টাস্ক যোগ করার বাটন
          ElevatedButton.icon(
            onPressed: _showAddTodoDialog,
            icon: const Icon(Icons.add),
            label: const Text('নতুন টাস্ক যোগ করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // নেভিগেশন প্রোভাইডারে বর্তমান রুট আপডেট করুন
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final navigationProvider = Provider.of<NavigationProvider>(context, listen: false);
      navigationProvider.updateRoute(AppRoutes.todo);
    });
    
    return BackNavigationHandler(
      isMainScreen: true,
      child: Consumer<TodoProvider>(
      builder: (context, todoProvider, _) {
        final todos = todoProvider.todos;
        final isSyncing = todoProvider.isSyncing;
        final languageProvider = Provider.of<LanguageProvider>(context);
        final bool isBangla = languageProvider.isBangla;
        
        return Scaffold(
          // অ্যাপ বার - টাইটেল এবং সিঙ্ক বাটন সহ
          appBar: AppBar(
            title: Text(isBangla ? 'টু-ডু লিস্ট' : 'To-Do List'),
            actions: [
              // সিঙ্ক প্রগ্রেস ইন্ডিকেটর বা সিঙ্ক বাটন
              if (isSyncing)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(Icons.cloud_sync),
                  onPressed: _syncWithGoogleDrive,
                  tooltip: 'Google Drive সিঙ্ক',
                ),
            ],
          ),
          drawer: const AppDrawer(),
          // মূল বডি - টুডু তালিকা বা খালি অবস্থা
          body: todos.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
                  itemCount: todos.length,
                  itemExtent: 80.0, // Fixed height for better performance
                  itemBuilder: (context, index) {
                    final todo = todos[index];
                    return RepaintBoundary(
                      child: Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      child: ListTile(
                        // চেকবক্স - টাস্ক সম্পূর্ণ হওয়ার স্ট্যাটাস
                        leading: Checkbox(
                          value: todo.isCompleted,
                          onChanged: (_) => _toggleTodoStatus(todo.id),
                        ),
                        // টাস্কের টাইটেল
                        title: Text(
                          todo.title,
                          style: TextStyle(
                            decoration: todo.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                            color: todo.isCompleted
                                ? Colors.grey
                                : Theme.of(context).textTheme.bodyLarge?.color,
                          ),
                        ),
                        // টাস্কের বিবরণ (যদি থাকে)
                        subtitle: todo.description != null
                            ? Text(
                                todo.description!,
                                style: TextStyle(
                                  decoration: todo.isCompleted
                                      ? TextDecoration.lineThrough
                                      : null,
                                  color: Colors.grey,
                                ),
                              )
                            : null,
                        // ডিলিট বাটন
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () => _deleteTodo(todo.id),
                        ),
                      ),
                    ),
                  );
                  },
                ),
          bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
          // ফ্লোটিং অ্যাকশন বাটন - নতুন টাস্ক যোগ করার জন্য
          floatingActionButton: FloatingActionButton(
            onPressed: _showAddTodoDialog,
            child: const Icon(Icons.add),
          ),
        );
      },
      ),
    );
  }
}