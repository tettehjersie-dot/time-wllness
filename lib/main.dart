import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'models/task_model.dart';
import 'models/focus_session.dart';
import 'providers/app_state.dart';
import 'screens/navigation_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(TaskAdapter());
  Hive.registerAdapter(FocusSessionAdapter());

  final appState = AppState();
  await appState.init();

  runApp(
    ChangeNotifierProvider(
      create: (context) => appState,
      child: const TimeWellnessApp(),
    ),
  );
}

class TimeWellnessApp extends StatelessWidget {
  const TimeWellnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Time Wellness',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
        ),
      ),
      home: const NavigationWrapper(),
    );
  }
}
