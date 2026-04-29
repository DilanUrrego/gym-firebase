import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/app_database.dart';
import 'firebase_options.dart';
import 'pages/exercises_page.dart';
import 'services/exercise_remote_service.dart';
import 'services/exercise_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final database = AppDatabase();
  final remoteService = ExerciseRemoteService();
  final repository = ExerciseRepository(
    localDb: database,
    remoteService: remoteService,
  );

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final ExerciseRepository repository;

  const MyApp({
    super.key,
    required this.repository,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task App Firebase',
      home: ExercisesPage(repository: repository),
    );
  }
}