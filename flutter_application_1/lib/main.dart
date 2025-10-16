import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/home_screen.dart'; // Importamos la nueva pantalla

// --- CONFIGURACIÓN DE FIREBASE ---
// La configuración ahora se maneja automáticamente por el plugin de FlutterFire,
// pero la dejamos aquí como referencia si la necesitas para el seeder.
const firebaseOptions = FirebaseOptions(
  apiKey: "AIzaSyCLYEsOrxYNAI4olKbhldAp4YafIdn9fOI",
  appId: "1:1030135158857:android:89fff9fdb8b09054e68798",
  messagingSenderId: "1030135158857",
  projectId: "pandelicia-bc9c8",
  storageBucket: "pandelicia-bc9c8.appspot.com",
);

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Usamos el `firebaseOptions` para asegurar la compatibilidad con el seeder.
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const PanDeliciaApp());
}

class PanDeliciaApp extends StatelessWidget {
  const PanDeliciaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pan Delicia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF4F1ED),
        primaryColor: const Color(0xFF2E2A26),
        fontFamily: 'Georgia',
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
          titleLarge: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF2E2A26)),
          bodyMedium: TextStyle(fontSize: 16, color: Color(0xFF5A524C)),
        ),
      ),
      home: const HomeScreen(), // La pantalla de inicio ahora está en su propio archivo
    );
  }
}

