import 'package:flutter/material.dart';
import '../../core/cinematic_theme.dart';
import 'manage_users.dart';
import 'manage_links.dart';

class AdminPanelScreen extends StatelessWidget {
  const AdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CinematicScaffold(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  "PANEL DE ADMINISTRACIÓN",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
            const Spacer(),
            const ShimmerTitle(text: "CENTRO DE COMANDO"),
            const SizedBox(height: 10),
            Text(
              "CONTROL TOTAL DEL SISTEMA",
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 4,
                fontWeight: FontWeight.bold,
                color: Colors.amber.withOpacity(0.8),
              ),
            ),
            const Spacer(),

            SizedBox(
              width: 500,
              child: Column(
                children: [
                  GlowingButton(
                    title: "GESTIÓN DE USUARIOS",
                    subtitle: "Crear cuentas, asignar roles y oficinas",
                    icon: Icons.people_outline,
                    color: Colors.amber,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ManageUsersScreen(),
                        ),
                      );
                    },
                  ),
                  GlowingButton(
                    title: "MÓDULOS Y ENLACES",
                    subtitle: "Configurar botones del Dashboard y Sucursales",
                    icon: Icons.dashboard_customize,
                    color: Colors.blue,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ManageLinksScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Spacer(flex: 2),
          ],
        ),
      ),
    );
  }
}
