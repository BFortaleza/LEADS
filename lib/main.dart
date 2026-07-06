import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'firebase_options.dart';
import 'services/auth_service.dart';
import 'screens/auth/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthService())],
      child: const FortalezaApp(),
    ),
  );
}

class FortalezaApp extends StatelessWidget {
  const FortalezaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistema de Leads V2',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF020617),
        textTheme: GoogleFonts.plusJakartaSansTextTheme(
          Theme.of(context).textTheme,
        ).apply(bodyColor: Colors.white),
        useMaterial3: true,
      ),
      // ENRUTADOR AUTOMÁTICO DE SESIÓN
      home: Consumer<AuthService>(
        builder: (context, auth, child) {
          // Si está verificando credenciales, muestra pantalla de carga
          if (auth.isLoading) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Colors.blue),
              ),
            );
          }
          // Si tiene datos de sesión, va al Dashboard. Si no, va al Login.
          return auth.currentUser != null
              ? const DashboardScreen()
              : const LoginScreen();
        },
      ),
    );
  }
}
