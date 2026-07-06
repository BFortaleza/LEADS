import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/cinematic_theme.dart';
import '../../services/auth_service.dart';
import '../admin/admin_panel.dart';
import '../modules/sucursales_screen.dart';

// ==========================================
// WIDGET AISLADO PARA EL RELOJ (EVITA PARPADEO)
// ==========================================
class _RelojCorporativo extends StatefulWidget {
  @override
  State<_RelojCorporativo> createState() => _RelojCorporativoState();
}

class _RelojCorporativoState extends State<_RelojCorporativo> {
  String _time = "";
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _time = DateFormat('HH:mm').format(DateTime.now());
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _time = DateFormat('HH:mm').format(DateTime.now()));
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _time,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
      ),
    );
  }
}

// ==========================================
// DASHBOARD PRINCIPAL
// ==========================================
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  IconData _getIcon(String iconName) {
    switch (iconName) {
      case 'share':
        return Icons.share;
      case 'map':
        return Icons.map;
      case 'transform':
        return Icons.transform;
      case 'table_chart':
        return Icons.table_chart;
      default:
        return Icons.link;
    }
  }

  Color _getColor(String colorName) {
    switch (colorName) {
      case 'green':
        return Colors.green;
      case 'blue':
        return Colors.blue;
      case 'purple':
        return Colors.purple;
      case 'orange':
        return Colors.orange;
      case 'teal':
        return Colors.teal;
      default:
        return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final user = authService.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF020617),
        body: Center(child: CircularProgressIndicator(color: Colors.blue)),
      );
    }

    return CinematicScaffold(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
        child: Column(
          children: [
            // HEADER CORPORATIVO
            Row(
              children: [
                Image.network(
                  'https://i.ibb.co/8yB0N1b/logo-blanco.png',
                  height: 40,
                ),
                const SizedBox(width: 20),
                Container(width: 1, height: 30, color: Colors.white24),
                const SizedBox(width: 20),

                _RelojCorporativo(), // EL RELOJ AHORA VIVE AQUÍ

                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      user.nombre.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      user.rol == 7
                          ? "ADMINISTRADOR SUPREMO"
                          : "OFICINA: ${user.oficina.isEmpty ? user.regional : user.oficina}",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: user.rol == 7 ? Colors.amber : Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 15),

                if (user.rol == 7)
                  IconButton(
                    icon: const Icon(Icons.settings, color: Colors.amber),
                    tooltip: "Panel de Administración",
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AdminPanelScreen(),
                        ),
                      );
                    },
                  ),

                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white54),
                  tooltip: "Cerrar Sesión",
                  onPressed: () async {
                    await authService.logout();
                  },
                ),
              ],
            ),

            const Spacer(),
            const ShimmerTitle(text: "GESTIÓN DE LEADS"),
            const SizedBox(height: 10),
            Text(
              "PANEL DE CONTROL CENTRALIZADO",
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 4,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.4),
              ),
            ),
            const Spacer(),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('enlaces_maestros')
                  .where('roles_permitidos', arrayContains: user.rol)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator(color: Colors.blue);
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Text(
                    "NO TIENES MÓDULOS ASIGNADOS",
                    style: TextStyle(color: Colors.white54, letterSpacing: 2),
                  );
                }

                return SizedBox(
                  width: 500,
                  child: Column(
                    children: snapshot.data!.docs.map((doc) {
                      var data = doc.data() as Map<String, dynamic>;
                      return GlowingButton(
                        title: data['titulo'] ?? 'MÓDULO',
                        subtitle: data['subtitulo'] ?? '',
                        icon: _getIcon(data['icono'] ?? 'link'),
                        color: _getColor(data['color'] ?? 'blue'),
                        onTap: () {
                          if (data['tipo'] == 'interno') {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                // AQUI ESTÁ LA CORRECCIÓN: SE PASA EL TÍTULO DINÁMICO
                                builder: (_) => SucursalesScreen(
                                  tituloModulo:
                                      data['titulo'] ?? 'MÓDULO INTERNO',
                                ),
                              ),
                            );
                          } else {
                            launchUrl(Uri.parse(data['url'] ?? ''));
                          }
                        },
                      );
                    }).toList(),
                  ),
                );
              },
            ),
            const Spacer(),
            const Text(
              "BANCO FORTALEZA 2026",
              style: TextStyle(
                fontSize: 10,
                letterSpacing: 3,
                fontWeight: FontWeight.bold,
                color: Colors.white38,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              "TODOS LOS DERECHOS RESERVADOS",
              style: TextStyle(
                fontSize: 8,
                letterSpacing: 2,
                color: Colors.white12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
