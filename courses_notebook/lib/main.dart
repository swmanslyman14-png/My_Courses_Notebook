import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/app_data.dart';
import 'data/assistant_data.dart';
import 'screens/login_screen.dart';
import 'screens/my_courses_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://sdgkoredkjaqkynkaawt.supabase.co',
    publishableKey: 'sb_publishable_2ysDkN9TyED6GWyX4HsELQ_8Jkgg3FT',
  );
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppData()),
        ChangeNotifierProvider(create: (_) => AssistantData()),
      ],
      child: const MyCoursesNotebook(),
    ),
  );
}

class MyCoursesNotebook extends StatelessWidget {
  const MyCoursesNotebook({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'My Courses Notebook',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF536DFE)),
    ),
    home: const SessionScreen(),
  );
}

class SessionScreen extends StatefulWidget {
  const SessionScreen({super.key});
  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  final auth = Supabase.instance.client.auth;
  late final stream = auth.onAuthStateChange;
  String? userId;
  Future<void>? loading;

  @override
  Widget build(BuildContext context) => StreamBuilder<AuthState>(
    stream: stream,
    builder: (context, snapshot) {
      final id = auth.currentUser?.id;
      if (id != userId) {
        userId = id;
        context.read<AppData>().clear(notify: false);
        context.read<AssistantData>().clear(notify: false);
        loading = id == null ? null : context.read<AppData>().load();
      }
      if (id == null) return const LoginScreen();
      return FutureBuilder<void>(
        future: loading,
        builder: (context, data) {
          if (data.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (data.hasError) {
            return Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Could not load your notebook.'),
                    TextButton(
                      onPressed: () => setState(
                        () => loading = context.read<AppData>().load(),
                      ),
                      child: const Text('Retry'),
                    ),
                    TextButton(
                      onPressed: () => auth.signOut(),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              ),
            );
          }
          return const MyCoursesScreen();
        },
      );
    },
  );
}
