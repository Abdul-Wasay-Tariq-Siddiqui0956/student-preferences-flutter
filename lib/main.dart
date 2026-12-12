import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: CampusNoticeScreen());
  }
}

class CampusNoticeScreen extends StatefulWidget {
  const CampusNoticeScreen({super.key});

  @override
  State<CampusNoticeScreen> createState() => _CampusNoticeScreenState();
}

class _CampusNoticeScreenState extends State<CampusNoticeScreen> {
  // Initialize Notification Plugin
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // State for Reminder Toggle
  bool _isReminderEnabled = true;

  // Notice Data
  final String noticeTitle = 'Mid-Term Exam Schedule Announced';
  final String noticeDate = 'Date: 15th November 2026';
  final String noticeDesc =
      'The mid-term exams will commence from next Monday. '
      'Please check the notice board or student portal for the detailed date sheet. '
      'Bring your ID cards to the exam hall.';

  @override
  void initState() {
    super.initState();
    _initNotifications();
  }

  // Setup & Request Permissions
  void _initNotifications() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    
    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(initializationSettings);

    // Request permission for Android 13+
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Share Notice Function
  void _shareNotice() {
    final shareText = '$noticeTitle\n\n$noticeDate\n\n$noticeDesc';
    Share.share(shareText, subject: noticeTitle);
  }

  // Trigger Local Reminder Function
  void _triggerReminder() async {
    if (!_isReminderEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reminders are disabled. Please enable them first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Reminder set! Notification in 3 seconds...')),
    );

    // 3-second delay just to demonstrate the local trigger
    Future.delayed(const Duration(seconds: 3), () async {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'campus_reminders', 
        'Campus Reminders',
        channelDescription: 'Channel for Campus Notice Reminders',
        importance: Importance.max,
        priority: Priority.high,
      );

      const NotificationDetails platformDetails =
          NotificationDetails(android: androidDetails);

      await flutterLocalNotificationsPlugin.show(
        0,
        'Reminder: $noticeTitle',
        'Don\'t forget! $noticeDate',
        platformDetails,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notice'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // 1. Notice Card UI
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        noticeTitle,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        noticeDate,
                        style:
                            const TextStyle(fontSize: 14, color: Colors.grey),
                      ),
                      const Divider(height: 24),
                      Text(
                        noticeDesc,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // 2. Share and Remind Buttons
              Row(
                children: [
                  // Share Button
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.share),
                        label: const Text('Share'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _shareNotice,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Remind Me Button
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.alarm),
                        label: const Text('Remind Me'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.shade800,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _triggerReminder,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const Divider(),

              // 3. Settings Toggle
              SwitchListTile(
                title: const Text(
                  'Enable Reminders',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Turn this off to disable local notifications'),
                value: _isReminderEnabled,
                activeColor: Colors.blue,
                onChanged: (bool value) {
                  setState(() {
                    _isReminderEnabled = value;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}