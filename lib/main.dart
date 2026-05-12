import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:taskvault/firebase_options.dart';
import 'package:taskvault/presentation/providers/auth_provider.dart';
import 'package:taskvault/core/theme/app_theme.dart';
import 'package:taskvault/data/repositories/auth_repository.dart';
import 'package:taskvault/data/repositories/task_repository.dart';
import 'package:taskvault/presentation/providers/task_provider.dart';
import 'package:taskvault/presentation/screens/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Configure status bar styling
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    systemNavigationBarColor: AppColors.primary,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const TaskVaultApp());
}

class TaskVaultApp extends StatelessWidget {
  const TaskVaultApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Set up repositories
    final authRepository = AuthRepository();
    final taskRepository = TaskRepository();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            taskRepository: taskRepository,
            authRepository: authRepository,
          ),
        ),
      ],
      child: MaterialApp(
        title: 'TaskVault',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const SplashScreen(),
      ),
    );
  }
}