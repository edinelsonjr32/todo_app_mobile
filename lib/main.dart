import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'env.dart';
import 'services/api_service.dart';
import 'store.dart';
import 'pages/login_page.dart';
import 'pages/task_list_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiService();
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthStore(api)),
        ChangeNotifierProvider(create: (_) => TaskStore(api)),
      ],
      child: MaterialApp(
        title: 'To-Do',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.light,
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF58CC02)), // verde Duolingo
          scaffoldBackgroundColor: const Color(0xFFF7FAFF),
          cardTheme: CardTheme(
            elevation: 0,
            color: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          appBarTheme: const AppBarTheme(
            elevation: 0,
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.black87,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const SplashDecider(),
      ),
    );
  }
}

class SplashDecider extends StatefulWidget {
  const SplashDecider({super.key});
  @override
  State<SplashDecider> createState() => _SplashDeciderState();
}

class _SplashDeciderState extends State<SplashDecider> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      final auth = context.read<AuthStore>();
      await auth.tryAutoLogin();
      if (!mounted) return;
      if (auth.isLogged) {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const TaskListPage()));
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => const LoginPage()));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Tela transitória enquanto decidimos a rota
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
