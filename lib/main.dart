import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

// --- 1. NOTIFICATION SERVICE (WITH SOUND) ---
class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(android: androidSettings);

    await _notificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notificationsPlugin.initialize(settings);
  }

  static Future<void> scheduleNotification(int id, String title, DateTime scheduledTime) async {
    if (scheduledTime.isBefore(DateTime.now())) return;

    // "Default" sound is triggered by setting importance to Max and priority to High
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'pro_planner_id_001', // Unique Channel ID
      'Task Reminders',     // Channel Name
      channelDescription: 'Alarm sounds for your tasks',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,       // Ensures sound plays
      enableVibration: true,
      sound: RawResourceAndroidNotificationSound('notification_sound'), // Optional: Custom or uses default if not found
    );

    const NotificationDetails platformDetails = NotificationDetails(android: androidDetails);

    await _notificationsPlugin.zonedSchedule(
      id,
      'Task Reminder',
      title,
      tz.TZDateTime.from(scheduledTime, tz.local),
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelAll() async => await _notificationsPlugin.cancelAll();
}

// --- 2. DATA MODEL ---
class TodoTask {
  final String id;
  String title;
  DateTime time;
  bool isDone;
  TodoTask({required this.id, required this.title, required this.time, this.isDone = false});
}

// --- 3. PROVIDER ---
class TodoProvider extends ChangeNotifier {
  final List<TodoTask> _tasks = [];
  List<TodoTask> get tasks => _tasks;

  double get completionRate => _tasks.isEmpty ? 0 : _tasks.where((t) => t.isDone).length / _tasks.length;

  void addTask(String title, DateTime time) {
    final newTask = TodoTask(id: DateTime.now().toString(), title: title, time: time);
    _tasks.insert(0, newTask);
    NotificationService.scheduleNotification(newTask.hashCode, title, time);
    notifyListeners();
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  void clearAll() {
    _tasks.clear();
    NotificationService.cancelAll();
    notifyListeners();
  }

  void toggleDone(String id) {
    int index = _tasks.indexWhere((t) => t.id == id);
    _tasks[index].isDone = !_tasks[index].isDone;
    notifyListeners();
  }
}

// --- 4. MAIN ---
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(
    ChangeNotifierProvider(
      create: (context) => TodoProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: const Color(0xFF6366F1)),
        home: const TodoHomeScreen(),
      ),
    ),
  );
}

// --- 5. UI ---
class TodoHomeScreen extends StatelessWidget {
  const TodoHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TodoProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Column(
        children: [
          _buildPremiumHeader(provider),
          Expanded(
            child: provider.tasks.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 10),
              itemCount: provider.tasks.length,
              itemBuilder: (context, index) => _TaskCard(task: provider.tasks[index]),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        label: const Text("Add Task", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        icon: const Icon(Icons.add, color: Colors.white),
        backgroundColor: const Color(0xFF6366F1),
      ),
    );
  }

  Widget _buildPremiumHeader(TodoProvider provider) {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 60, 25, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF1E293B), Color(0xFF334155)]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Today's Progress", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              IconButton(
                onPressed: () => provider.clearAll(),
                icon: const Icon(Icons.delete_sweep, color: Colors.redAccent),
              )
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: provider.completionRate,
            backgroundColor: Colors.white10,
            color: const Color(0xFF6366F1),
            borderRadius: BorderRadius.circular(10),
            minHeight: 10,
          ),
          const SizedBox(height: 10),
          Text("${(provider.completionRate * 100).toInt()}% of tasks completed", style: const TextStyle(color: Colors.white60)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(child: Icon(Icons.task_alt, size: 100, color: Colors.grey.withOpacity(0.3)));
  }
}

class _TaskCard extends StatelessWidget {
  final TodoTask task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TodoProvider>(context, listen: false);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
      ),
      child: ListTile(
        leading: Checkbox(
          value: task.isDone,
          onChanged: (_) => provider.toggleDone(task.id),
        ),
        title: Text(task.title, style: TextStyle(
          fontWeight: FontWeight.bold,
          decoration: task.isDone ? TextDecoration.lineThrough : null,
          color: task.isDone ? Colors.grey : Colors.black,
        )),
        subtitle: Text(DateFormat('jm').format(task.time), style: const TextStyle(color: Color(0xFF6366F1))),
        trailing: IconButton(
          icon: const Icon(Icons.close, color: Colors.redAccent),
          onPressed: () => provider.deleteTask(task.id),
        ),
      ),
    );
  }
}

void _showAddSheet(BuildContext context) {
  final controller = TextEditingController();
  TimeOfDay? time;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    builder: (context) => StatefulBuilder(
      builder: (context, setST) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom + 30, left: 30, right: 30, top: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: controller, decoration: const InputDecoration(hintText: "Enter task name")),
            ListTile(
              title: Text(time == null ? "Select Time" : time!.format(context)),
              trailing: const Icon(Icons.timer),
              onTap: () async {
                final p = await showTimePicker(context: context, initialTime: TimeOfDay.now());
                if (p != null) setST(() => time = p);
              },
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6366F1), minimumSize: const Size(double.infinity, 50)),
              onPressed: () {
                if (controller.text.isNotEmpty && time != null) {
                  final now = DateTime.now();
                  Provider.of<TodoProvider>(context, listen: false).addTask(
                      controller.text,
                      DateTime(now.year, now.month, now.day, time!.hour, time!.minute)
                  );
                  Navigator.pop(context);
                }
              },
              child: const Text("Save Task", style: TextStyle(color: Colors.white)),
            )
          ],
        ),
      ),
    ),
  );
}