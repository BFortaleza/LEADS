import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/cinematic_theme.dart';
import '../../services/auth_service.dart';

class SucursalesScreen extends StatefulWidget {
  final String tituloModulo;
  const SucursalesScreen({super.key, required this.tituloModulo});

  @override
  State<SucursalesScreen> createState() => _SucursalesScreenState();
}

class _SucursalesScreenState extends State<SucursalesScreen> {
  String _agrupacion = 'REGIONAL'; // Puede ser 'REGIONAL' o 'CIUDAD'
  String _busquedaSucursal = ""; // NUEVO: Búsqueda de sucursales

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
    final user = Provider.of<AuthService>(context).currentUser;
    if (user == null) return const Scaffold(backgroundColor: Color(0xFF020617));

    // QUERY DE OFICINAS SEGÚN ROL
    Query querySucursales = FirebaseFirestore.instance.collection('sucursales');
    if (user.rol == 3) {
      querySucursales = querySucursales.where(
        'nombre',
        isEqualTo: user.oficina,
      );
    } else if (user.rol == 4) {
      querySucursales = querySucursales.where('ciudad', isEqualTo: user.ciudad);
    } else if (user.rol == 5) {
      querySucursales = querySucursales.where(
        'regional',
        isEqualTo: user.regional,
      );
    }

    return CinematicScaffold(
      child: Column(
        children: [
          // CABECERA DINÁMICA Y SELECTOR
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.tituloModulo,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      Text(
                        "VISTA FILTRADA PARA: ${user.nombre}",
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.amber,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),

                // SELECTOR DE AGRUPACIÓN (GLASSMORPHISM)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.white.withOpacity(0.1)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: const Color(0xFF0F172A),
                      value: _agrupacion,
                      icon: const Icon(Icons.filter_list, color: Colors.blue),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'REGIONAL',
                          child: Text("Agrupar por: MACRO REGIONAL"),
                        ),
                        DropdownMenuItem(
                          value: 'CIUDAD',
                          child: Text("Agrupar por: CIUDAD"),
                        ),
                      ],
                      onChanged: (val) => setState(() => _agrupacion = val!),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ==========================================
                  // SECCIÓN: REPORTES (DENTRO DEL MÓDULO)
                  // ==========================================
                  const Text(
                    "REPORTES GERENCIALES Y DASHBOARDS",
                    style: TextStyle(
                      color: Colors.white54,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 15),

                  StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('enlaces_reportes')
                        .where('roles_permitidos', arrayContains: user.rol)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting)
                        return const SizedBox.shrink();
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Text(
                          "No hay reportes visibles para tu rol en este momento.",
                          style: TextStyle(color: Colors.white24, fontSize: 11),
                        );
                      }

                      // NUEVO FILTRO EN TIEMPO DE EJECUCIÓN POR REGIÓN
                      var reportesVisibles = snapshot.data!.docs.where((doc) {
                        var data = doc.data() as Map<String, dynamic>;
                        String filtroRegional =
                            data['filtro_regional'] ?? 'TODAS';

                        // Si es TODAS, o el usuario es Administrador(7) o Gerencia Gral(6), lo ven siempre
                        if (filtroRegional == 'TODAS' || user.rol >= 6)
                          return true;

                        // Si tiene un filtro regional, validamos que coincida con la región del usuario
                        return user.regional == filtroRegional;
                      }).toList();

                      if (reportesVisibles.isEmpty) {
                        return const Text(
                          "No hay reportes asignados a tu región actual.",
                          style: TextStyle(color: Colors.white24, fontSize: 11),
                        );
                      }

                      return Wrap(
                        spacing: 20,
                        runSpacing: 20,
                        children: reportesVisibles.map((doc) {
                          var data = doc.data() as Map<String, dynamic>;
                          return SizedBox(
                            width: 320,
                            child: GlowingButton(
                              compact: true,
                              title: data['titulo'] ?? '',
                              subtitle: data['subtitulo'] ?? '',
                              icon: _getIcon(data['icono'] ?? 'table_chart'),
                              color: _getColor(data['color'] ?? 'amber'),
                              onTap: () =>
                                  launchUrl(Uri.parse(data['url'] ?? '')),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),

                  const SizedBox(height: 40),
                  const Divider(color: Colors.white12),
                  const SizedBox(height: 20),

                  // ==========================================
                  // SECCIÓN: OFICINAS (AGRUPACIÓN GLASSMORPHISM)
                  // ==========================================

                  // --- NUEVO BUSCADOR VISUAL ---
                  Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: TextField(
                      onChanged: (val) =>
                          setState(() => _busquedaSucursal = val.toLowerCase()),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: "Buscar agencia o ciudad...",
                        hintStyle: TextStyle(color: Colors.white30),
                        border: InputBorder.none,
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.white54,
                          size: 20,
                        ),
                      ),
                    ),
                  ),

                  const Text(
                    "RED DE AGENCIAS Y OFICINAS",
                    style: TextStyle(
                      color: Colors.white54,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 15),

                  StreamBuilder<QuerySnapshot>(
                    stream: querySucursales.snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting)
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.blue),
                        );
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                        return const Text(
                          "NO HAY SUCURSALES ASIGNADAS A TU PERFIL",
                          style: TextStyle(color: Colors.white54),
                        );

                      // ALGORITMO DE AGRUPACIÓN DINÁMICO + FILTRO
                      Map<String, List<Map<String, dynamic>>> jerarquia = {};
                      for (var doc in snapshot.data!.docs) {
                        var data = doc.data() as Map<String, dynamic>;

                        // Lógica de Filtrado por búsqueda
                        String nombreOf = (data['nombre'] ?? '')
                            .toString()
                            .toLowerCase();
                        String ciudadOf = (data['ciudad'] ?? '')
                            .toString()
                            .toLowerCase();

                        if (_busquedaSucursal.isNotEmpty &&
                            !nombreOf.contains(_busquedaSucursal) &&
                            !ciudadOf.contains(_busquedaSucursal)) {
                          continue; // Salta si no coincide
                        }

                        String claveGrupo = _agrupacion == 'REGIONAL'
                            ? (data['regional'] ?? 'SIN REGIONAL')
                            : (data['ciudad'] ?? 'SIN CIUDAD');

                        jerarquia.putIfAbsent(claveGrupo, () => []);
                        jerarquia[claveGrupo]!.add(data);
                      }

                      // Remover grupos vacíos después del filtrado
                      jerarquia.removeWhere((key, value) => value.isEmpty);

                      var clavesOrdenadas = jerarquia.keys.toList()..sort();

                      return Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: Column(
                          children: clavesOrdenadas.map((grupo) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 20),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.2),
                                    blurRadius: 15,
                                    spreadRadius: 2,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 10,
                                    sigmaY: 10,
                                  ),
                                  child: Container(
                                    color: Colors.white.withOpacity(0.03),
                                    child: ExpansionTile(
                                      initiallyExpanded:
                                          true, // CORREGIDO: CONTRAÍDO POR DEFECTO
                                      iconColor: Colors.blue,
                                      collapsedIconColor: Colors.white54,
                                      title: Text(
                                        grupo,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                          letterSpacing: 2,
                                          fontSize: 16,
                                        ),
                                      ),
                                      children: [
                                        GridView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          padding: const EdgeInsets.only(
                                            left: 20,
                                            right: 20,
                                            bottom: 20,
                                          ),
                                          gridDelegate:
                                              const SliverGridDelegateWithFixedCrossAxisCount(
                                                crossAxisCount: 3,
                                                crossAxisSpacing: 15,
                                                mainAxisSpacing: 15,
                                                childAspectRatio: 3.5,
                                              ),
                                          itemCount: jerarquia[grupo]!.length,
                                          itemBuilder: (context, index) {
                                            var oficina =
                                                jerarquia[grupo]![index];
                                            return CinematicCard(
                                              onTap: () => launchUrl(
                                                Uri.parse(oficina['url'] ?? ''),
                                              ),
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 15,
                                                    ),
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons.store,
                                                      color: Colors.white70,
                                                      size: 20,
                                                    ),
                                                    const SizedBox(width: 10),
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .center,
                                                        children: [
                                                          Text(
                                                            oficina['nombre'],
                                                            style:
                                                                const TextStyle(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .bold,
                                                                  fontSize: 12,
                                                                ),
                                                            maxLines: 1,
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                          if (_agrupacion ==
                                                              'REGIONAL')
                                                            Text(
                                                              oficina['ciudad'],
                                                              style:
                                                                  const TextStyle(
                                                                    color: Colors
                                                                        .white30,
                                                                    fontSize: 9,
                                                                  ),
                                                            ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
