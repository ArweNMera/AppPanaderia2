import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:pandelicia/providers/auth_provider.dart';
import 'package:pandelicia/providers/cart_provider.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'screens/auth_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const PanDeliciaApp());
}

class PanDeliciaApp extends StatelessWidget {
  const PanDeliciaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthProvider()),
        ChangeNotifierProvider(create: (context) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'Pan Delicia',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: const Color(0xFFF4F1ED),
          primaryColor: const Color(0xFF2E2A26),
          fontFamily: 'Georgia',
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E2A26)),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            iconTheme: IconThemeData(color: Color(0xFF2E2A26)),
            titleTextStyle: TextStyle(
              color: Color(0xFF2E2A26),
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Georgia',
            ),
          ),
          textTheme: const TextTheme(
            titleLarge: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E2A26),
            ),
            bodyMedium: TextStyle(
              fontSize: 16,
              color: Color(0xFF5A524C),
            ),
          ),
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}
