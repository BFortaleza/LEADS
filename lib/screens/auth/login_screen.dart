import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/cinematic_theme.dart';
import '../../services/auth_service.dart';
import '../dashboard/dashboard_screen.dart'; // <-- AGREGA ESTE IMPORT ARRIBA

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _emailNode = FocusNode();

  // Variables de estado
  bool _obscurePassword = true; // Controla el "ojito" de la contraseña
  String _statusMessage = "INGRESE SUS CREDENCIALES";
  Color _statusColor = Colors.blue;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation =
        Tween<double>(
            begin: 0.0,
            end: 10.0,
          ).chain(CurveTween(curve: Curves.elasticIn)).animate(_shakeController)
          ..addStatusListener((status) {
            if (status == AnimationStatus.completed) _shakeController.reset();
          });

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _emailNode.requestFocus(),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _emailNode.dispose();
    super.dispose();
  }

  void _mostrarError(String msg) {
    _shakeController.forward();
    setState(() {
      _statusMessage = msg;
      _statusColor = Colors.redAccent;
    });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _statusMessage = "INGRESE SUS CREDENCIALES";
          _statusColor = Colors.blue;
        });
      }
    });
  }

  // ... (dentro de tu clase)
  void _intentarLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _mostrarError("COMPLETE TODOS LOS CAMPOS");
      return;
    }

    final authService = Provider.of<AuthService>(context, listen: false);
    final error = await authService.login(
      _emailController.text,
      _passwordController.text,
    );

    if (error != null) {
      _mostrarError(error);
    } else {
      // NAVEGACIÓN REAL AL DASHBOARD
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const DashboardScreen()),
        );
      }
    }
  }
  // ... (resto del código)

  @override
  Widget build(BuildContext context) {
    final isLoading = Provider.of<AuthService>(context).isLoading;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: CinematicScaffold(
        child: AnimatedBuilder(
          animation: _shakeAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(sin(_shakeAnimation.value * pi) * 10, 0),
              child: child,
            );
          },
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // LOGO PRINCIPAL
                Image.network(
                  'https://i.ibb.co/8yB0N1b/logo-blanco.png',
                  height: 60,
                ),
                const SizedBox(height: 50),

                // CAJA DE LOGIN PROFESIONAL
                Container(
                  width: 350,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 40,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withOpacity(0.6),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: _statusColor == Colors.redAccent
                          ? Colors.red.withOpacity(0.5)
                          : Colors.white12,
                      width: _statusColor == Colors.redAccent ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _statusColor == Colors.redAccent
                            ? Colors.red.withOpacity(0.2)
                            : Colors.black.withOpacity(0.6),
                        blurRadius: 40,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "SISTEMA DE LEADS",
                        style: TextStyle(
                          letterSpacing: 3,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 30),

                      // INPUT CORREO
                      TextField(
                        controller: _emailController,
                        focusNode: _emailNode,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        decoration: InputDecoration(
                          hintText: "CORREO INSTITUCIONAL",
                          hintStyle: const TextStyle(
                            color: Colors.white30,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                          prefixIcon: const Icon(
                            Icons.email,
                            color: Colors.white54,
                            size: 20,
                          ),
                          filled: true,
                          fillColor: Colors.black26,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),

                      // INPUT CONTRASEÑA (CON OJITO CONFIGURADO)
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                        onSubmitted: (_) => _intentarLogin(),
                        decoration: InputDecoration(
                          hintText: "CONTRASEÑA",
                          hintStyle: const TextStyle(
                            color: Colors.white30,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                          prefixIcon: const Icon(
                            Icons.lock,
                            color: Colors.white54,
                            size: 20,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                              color: Colors.white54,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                          ),
                          filled: true,
                          fillColor: Colors.black26,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(15),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),

                      // BOTÓN DE ACCESO / ESTADO
                      if (isLoading)
                        const SizedBox(
                          width: 40,
                          height: 40,
                          child: CircularProgressIndicator(
                            color: Colors.blue,
                            strokeWidth: 3,
                          ),
                        )
                      else
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.withOpacity(0.2),
                              foregroundColor: Colors.blue,
                              side: const BorderSide(color: Colors.blue),
                              padding: const EdgeInsets.symmetric(vertical: 15),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            onPressed: _intentarLogin,
                            child: const Text(
                              "INGRESAR",
                              style: TextStyle(
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),

                      const SizedBox(height: 20),

                      // MENSAJE DE ESTADO DINÁMICO
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          _statusMessage,
                          key: ValueKey(_statusMessage),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _statusColor,
                            fontSize: 10,
                            letterSpacing: 1.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
