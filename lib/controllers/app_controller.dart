import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/todo_item.dart';
import '../models/client_meeting.dart';
import 'package:get_storage/get_storage.dart';

class AppController extends GetxController {
  final _storage = GetStorage();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var todos = <TodoItem>[].obs;
  var meetings = <ClientMeeting>[].obs;
  
  // Day-wise support
  var selectedDate = DateTime.now().obs;

  // Theme support
  var isDarkMode = true.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
    // pruneOldData(); // Removed for permanent persistence
    if (todos.isEmpty) {
      _loadInitialTodos();
    }
    
    // Listen for auth changes to sync data
    _auth.authStateChanges().listen((user) {
      if (user != null) {
        syncWithFirestore();
      } else {
        // Clear local sensitive data on logout if needed
        todos.clear();
        meetings.clear();
      }
    });
  }

  void saveData() {
    _storage.write('todos', todos.map((t) => t.toJson()).toList());
    _storage.write('meetings', meetings.map((m) => m.toJson()).toList());
    _storage.write('isDarkMode', isDarkMode.value);
    _storage.write('orderSheetStatus', orderSheetStatus.value);
    _storage.write('kamSheetStatus', kamSheetStatus.value);
    _storage.write('orderRemark', orderRemark.value);
    _storage.write('kamRemark', kamRemark.value);
    
    _syncToFirestore();
  }

  void loadData() {
    isDarkMode.value = _storage.read('isDarkMode') ?? true;
    orderSheetStatus.value = _storage.read('orderSheetStatus') ?? 'Pending';
    kamSheetStatus.value = _storage.read('kamSheetStatus') ?? 'Pending';
    orderRemark.value = _storage.read('orderRemark') ?? '';
    kamRemark.value = _storage.read('kamRemark') ?? '';

    final storedTodos = _storage.read<List>('todos');
    if (storedTodos != null) {
      todos.assignAll(storedTodos.map((t) => TodoItem.fromJson(Map<String, dynamic>.from(t))).toList());
    }

    final storedMeetings = _storage.read<List>('meetings');
    if (storedMeetings != null) {
      meetings.assignAll(storedMeetings.map((m) => ClientMeeting.fromJson(Map<String, dynamic>.from(m))).toList());
    }
  }

  Future<void> syncWithFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Sync Todos
      final todoSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .get();
      
      if (todoSnapshot.docs.isNotEmpty) {
        todos.assignAll(todoSnapshot.docs
            .map((doc) => TodoItem.fromJson(doc.data()))
            .toList());
      }

      // Sync Meetings
      final meetingSnapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meetings')
          .get();
      
      if (meetingSnapshot.docs.isNotEmpty) {
        meetings.assignAll(meetingSnapshot.docs
            .map((doc) => ClientMeeting.fromJson(doc.data()))
            .toList());
      }
      
      saveData(); // Update local storage with cloud data
    } catch (e) {
      print("Error syncing with Firestore: $e");
    }
  }

  Future<void> _syncToFirestore() async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Basic batch write for efficiency
      final batch = _firestore.batch();
      
      // Clear existing (Simple sync for now, can be improved with timestamps)
      // Note: Re-syncing the whole list might be heavy if list is large
      
      final userDoc = _firestore.collection('users').doc(user.uid);
      
      // Update global user data
      batch.set(userDoc, {
        'lastSync': FieldValue.serverTimestamp(),
        'isDarkMode': isDarkMode.value,
        'orderSheetStatus': orderSheetStatus.value,
        'kamSheetStatus': kamSheetStatus.value,
      }, SetOptions(merge: true));

      // For a real app, you'd sync individual items. Here we'll just push the current state.
      // In a production app, use Firestore's offline persistence instead of manual sync.
      
      await batch.commit();
    } catch (e) {
      print("Error pushing to Firestore: $e");
    }
  }

/*
  void pruneOldData() {
     // Removed to ensure data persists until user deletes
  }
*/

  void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
    Get.changeThemeMode(isDarkMode.value ? ThemeMode.dark : ThemeMode.light);
    saveData();
  }

  void initializeDailyProtocol() {
    var fixedTasks = _getDailyTasks();
    // Avoid duplicates for the same day if possible, or just append
    // For simplicity and "reset" behavior, we might want to clear specific categories or just add missing ones.
    // Let's just add them if they don't exist by title for today.
    
    // We update date to current selected date so they appear on the day we are planning for
    var targetDate = selectedDate.value;
    
    for (var task in fixedTasks) {
      // Update task date to selected date
      var newTask = TodoItem(
        id: '${task.id}_${targetDate.year}_${targetDate.month}_${targetDate.day}', // Unique ID for that day
        title: task.title,
        category: task.category,
        date: targetDate,
        remark: task.remark,
        isCompleted: false
      );
      
      // Check if we already have this task for this day
      bool exists = todos.any((t) => 
        t.title == newTask.title && 
        t.category == newTask.category && 
        isSameDay(t.date, targetDate)
      );

      if (!exists) {
        todos.add(newTask);
      }
    }
    saveData();
  }

  List<TodoItem> _getDailyTasks() {
    return [
      // Morning Setup
      TodoItem(id: 'daily_1', title: 'Calibrate HUD & Neural Link', category: 'Morning Setup', date: DateTime.now()),
      TodoItem(id: 'daily_2', title: 'System Diagnostics Check', category: 'Morning Setup', date: DateTime.now()),
      TodoItem(id: 'daily_3', title: 'Review Orbital Order Sheet', category: 'Morning Setup', date: DateTime.now()),
      
      // Scrum
      TodoItem(id: 'daily_4', title: 'Conduct Daily Sync Scrum', category: 'Scrum / Team Sync', date: DateTime.now()),
      TodoItem(id: 'daily_5', title: 'Identify Operational Objectives', category: 'Scrum / Team Sync', date: DateTime.now()),
      
      // Execution
      TodoItem(id: 'daily_6', title: 'Execute High Priority Modules', category: 'Execution Phase', date: DateTime.now()),
      TodoItem(id: 'daily_7', title: 'Monitor Signal Traffic', category: 'Execution Phase', date: DateTime.now()),
      
      // Management
      TodoItem(id: 'daily_8', title: 'Update KAM Sector Status', category: 'Management & Monitoring', date: DateTime.now()),
      TodoItem(id: 'daily_9', title: 'Verify Protocol Compliance', category: 'Management & Monitoring', date: DateTime.now()),
      
      // Wrap-up
      TodoItem(id: 'daily_10', title: 'Initiate End-of-Day Sequence', category: 'End of Day Wrap-Up', date: DateTime.now()),
      TodoItem(id: 'daily_11', title: 'Data Backup & Encryption', category: 'End of Day Wrap-Up', date: DateTime.now()),
    ];
  }

  void _loadInitialTodos() {
    // initializeDailyProtocol(); // Don't auto-load for now to respect day-wise selection, user must click button
  }

  void toggleTodo(String id) {
    var index = todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      todos[index].isCompleted = !todos[index].isCompleted;
      todos.refresh();
      saveData();
    }
  }

  void updateRemark(String id, String remark) {
    var index = todos.indexWhere((t) => t.id == id);
    if (index != -1) {
      todos[index].remark = remark;
      todos.refresh();
      saveData();
    }
  }
  
  bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  List<TodoItem> getTodosByCategory(String category) {
    return todos.where((t) => 
      t.category == category && 
      isSameDay(t.date, selectedDate.value)
    ).toList();
  }

  void addMeeting(ClientMeeting meeting) {
    meetings.add(meeting);
    saveData();
  }

  void addTodo(String title, String category) {
    todos.add(TodoItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      category: category,
      date: selectedDate.value,
    ));
    saveData();
  }

  // --- Vitality Logic ---
  double get vitalityLevel {
    if (todos.isEmpty) return 0.5;
    double taskProgress = todos.where((t) => t.isCompleted).length / todos.length;
    double sheetProgress = 0.0;
    if (orderSheetStatus.value == 'Done') sheetProgress += 0.5;
    if (kamSheetStatus.value == 'Done') sheetProgress += 0.5;
    
    return (taskProgress * 0.7) + (sheetProgress * 0.3);
  }

  String get vitalityStatus {
    double v = vitalityLevel;
    if (v > 0.8) return 'OPTIMIZED';
    if (v > 0.4) return 'STABLE';
    return 'CRITICAL';
  }

  // --- Sheet & Reporting Logic ---
  var orderSheetStatus = 'Pending'.obs;
  var kamSheetStatus = 'Pending'.obs;
  var orderRemark = ''.obs;
  var kamRemark = ''.obs;

  String generateDailyReport() {
    String report = "📅 TEAM LEAD EOD REPORT\n\n";
    report += "✅ Tasks: ${todos.where((t) => t.isCompleted).length}/${todos.length}\n";
    report += "📋 Order Sheet: ${orderSheetStatus.value} (${orderRemark.value})\n";
    report += "📋 KAM Sheet: ${kamSheetStatus.value} (${kamRemark.value})\n";
    report += "👥 Meetings: ${meetings.where((m) => m.date.day == selectedDate.value.day).length}\n";
    return report;
  }
}


