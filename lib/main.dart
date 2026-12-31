import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'firebase_options.dart';
import 'services.dart';
import 'screens/auth.dart';
import 'screens/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SoukApp());
}

class SoukApp extends StatelessWidget {
  const SoukApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Souk',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0F5E63), tertiary: const Color(0xFFE9A23B)),
          scaffoldBackgroundColor: const Color(0xFFFBF6EE),
          inputDecorationTheme: const InputDecorationTheme(
              filled: true, fillColor: Colors.white, border: OutlineInputBorder()),
        ),
        home: StreamBuilder(
          stream: auth.authStateChanges(),
          builder: (_, s) {
            if (s.connectionState == ConnectionState.waiting) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }
            return s.data == null ? const AuthScreen() : HomeScreen(key: ValueKey(s.data!.uid));
          },
        ),
      );
}
