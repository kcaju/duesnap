import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/expense_provider.dart';
import 'views/home_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ExpenseProvider()),
      ],
      child: MaterialApp(
        title: 'DueSnap - Bill Storing',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF00C853),
            primary: const Color(0xFF00C853),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          fontFamily: 'Outfit',
          tabBarTheme: const TabBarThemeData(
            labelColor: Color(0xFF00C853),
            unselectedLabelColor: Colors.grey,
            indicatorColor: Color(0xFF00C853),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
