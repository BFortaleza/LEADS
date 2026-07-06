import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../core/cinematic_theme.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final Map<int, String> _roles = {
    1: 'Redes Sociales',
    2: 'Call Center',
    3: 'Oficinas',
    4: 'Gerencia Ciudad',
    5: 'Gerencia Regional',
    6: 'Gerencia General',
    7: 'Administrador',
    8: 'Marketing',
  };

  String _searchQuery = "";
  String _agrupacion = 'REGIONAL';

  List<Map<String, dynamic>> _todasLasSucursales = [];
  final List<String> _regionales = [
    'OCCIDENTE',
    'CENTRO',
    'ORIENTE',
    'NACIONAL',
  ];
  List<String> _ciudadesDisponibles = [];
  List<String> _oficinasDisponibles = [];

  @override
  void initState() {
    super.initState();
    _cargarEstructura();
  }

  Future<void> _cargarEstructura() async {
    var snapshot = await FirebaseFirestore.instance
        .collection('sucursales')
        .get();
    if (mounted)
      setState(
        () => _todasLasSucursales = snapshot.docs.map((d) => d.data()).toList(),
      );
  }

  List<String> _generarTabs() {
    if (_agrupacion == 'REGIONAL') {
      return ['TODOS', ..._regionales];
    } else if (_agrupacion == 'CIUDAD') {
      var ciudades = _todasLasSucursales
          .map((s) => s['ciudad'].toString())
          .toSet()
          .toList();
      ciudades.sort();
      return ['TODOS', ...ciudades];
    } else {
      return [
        'TODOS',
        'Redes Sociales',
        'Call Center',
        'Oficinas',
        'Gerencias',
        'Administrador',
      ];
    }
  }

  void _actualizarCiudades(String regional) {
    var filtro = _todasLasSucursales
        .where((s) => s['regional'] == regional)
        .map((s) => s['ciudad'].toString())
        .toSet()
        .toList();
    setState(() {
      _ciudadesDisponibles = filtro;
      _oficinasDisponibles = [];
    });
  }

  void _actualizarOficinas(String ciudad) {
    var filtro = _todasLasSucursales
        .where((s) => s['ciudad'] == ciudad)
        .map((s) => s['nombre'].toString())
        .toSet()
        .toList();
    setState(() => _oficinasDisponibles = filtro);
  }

  // --- CARGA MASIVA DE USUARIOS (BLINDADA CONTRA ERRORES DE EXCEL) ---
  void _mostrarDialogoCargaMasiva() {
    final TextEditingController masivoCtrl = TextEditingController();
    bool cargando = false;
    String estadoProceso = "PROCESAR LOTES";

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.blue),
              ),
              title: const Text(
                "CARGA MASIVA DE USUARIOS",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: 600,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Pega desde Excel. Orden estricto (Separado por columnas):\nNOMBRE | CORREO | CLAVE (Mín 6) | ID_ROL (1-7) | REGIONAL | CIUDAD | OFICINA",
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: masivoCtrl,
                      maxLines: 10,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.black26,
                        hintText:
                            "JUAN PEREZ\tjuan@banco.com\t123456\t3\tOCCIDENTE\tPTS\tAGENCIA CENTRAL",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                if (cargando)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                      estadoProceso,
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "CANCELAR",
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      if (masivoCtrl.text.trim().isEmpty) return;
                      setStateDialog(() => cargando = true);

                      List<String> filas = masivoCtrl.text.split('\n');
                      int procesados = 0;
                      int fallidos = 0;

                      try {
                        // 1. Inicialización segura de Temp App
                        FirebaseApp? tempApp;
                        try {
                          tempApp = Firebase.app('tempBulkUsers');
                        } catch (e) {
                          tempApp = await Firebase.initializeApp(
                            name: 'tempBulkUsers',
                            options: Firebase.app().options,
                          );
                        }

                        final auth = FirebaseAuth.instanceFor(app: tempApp);
                        final db = FirebaseFirestore.instance;

                        // 2. Procesamiento fila por fila aislado (try-catch interno)
                        for (int i = 0; i < filas.length; i++) {
                          String fila = filas[i];
                          if (fila.trim().isEmpty) continue;

                          setStateDialog(
                            () => estadoProceso =
                                "PROCESANDO FILA ${i + 1} DE ${filas.length}...",
                          );

                          List<String> col = fila.split('\t');
                          if (col.length >= 7) {
                            try {
                              UserCredential cred = await auth
                                  .createUserWithEmailAndPassword(
                                    email: col[1].trim().toLowerCase(),
                                    password: col[2].trim(),
                                  );
                              await db
                                  .collection('usuarios')
                                  .doc(cred.user!.uid)
                                  .set({
                                    'nombre': col[0].trim().toUpperCase(),
                                    'correo': col[1].trim().toLowerCase(),
                                    'rol': int.tryParse(col[3].trim()) ?? 3,
                                    'regional': col[4].trim().toUpperCase(),
                                    'ciudad': col[5].trim().toUpperCase(),
                                    'oficina': col[6].trim().toUpperCase(),
                                    'activo': true,
                                  });
                              procesados++;
                            } catch (errorFila) {
                              // Si falla un usuario, anota y sigue
                              print("Fallo en fila ${i + 1}: $errorFila");
                              fallidos++;
                            }
                          } else {
                            fallidos++;
                          }
                        }

                        await tempApp.delete(); // Cerrar app temporal

                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "PROCESO TERMINADO. Éxito: $procesados | Fallidos: $fallidos",
                              ),
                              backgroundColor: fallidos > 0
                                  ? Colors.orange
                                  : Colors.green,
                              duration: const Duration(seconds: 5),
                            ),
                          );
                        }
                      } catch (e) {
                        setStateDialog(() => cargando = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("ERROR GLOBAL: $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text("PROCESAR LOTES"),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  void _mostrarDialogoEditar(String docId, Map<String, dynamic> currentData) {
    final nombreCtrl = TextEditingController(text: currentData['nombre']);

    int rolSeleccionado = currentData['rol'] ?? 3;
    String regionalSeleccionada = currentData['regional'] ?? _regionales.first;
    String? ciudadSeleccionada = currentData['ciudad'] == ''
        ? null
        : currentData['ciudad'];
    String? oficinaSeleccionada = currentData['oficina'] == ''
        ? null
        : currentData['oficina'];
    bool activo = currentData['activo'] ?? true;
    bool cargando = false;

    var filtroCiudades = _todasLasSucursales
        .where((s) => s['regional'] == regionalSeleccionada)
        .map((s) => s['ciudad'].toString())
        .toSet()
        .toList();
    var filtroOficinas = _todasLasSucursales
        .where((s) => s['ciudad'] == ciudadSeleccionada)
        .map((s) => s['nombre'].toString())
        .toSet()
        .toList();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.blue),
              ),
              title: const Text(
                "EDITAR USUARIO",
                style: TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Nombre Completo",
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Correo (No editable): ${currentData['correo']}",
                      style: const TextStyle(
                        color: Colors.white54,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    SwitchListTile(
                      title: const Text(
                        "Usuario Activo",
                        style: TextStyle(color: Colors.white),
                      ),
                      activeColor: Colors.green,
                      value: activo,
                      onChanged: (val) => setStateDialog(() => activo = val),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<int>(
                      value: _roles.containsKey(rolSeleccionado)
                          ? rolSeleccionado
                          : 3,
                      dropdownColor: const Color(0xFF0F172A),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Nivel de Acceso",
                      ),
                      items: _roles.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setStateDialog(() => rolSeleccionado = val!),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: _regionales.contains(regionalSeleccionada)
                          ? regionalSeleccionada
                          : _regionales.first,
                      dropdownColor: const Color(0xFF0F172A),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Macro Regional",
                      ),
                      items: _regionales
                          .map(
                            (r) => DropdownMenuItem(value: r, child: Text(r)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setStateDialog(() {
                          regionalSeleccionada = val!;
                          ciudadSeleccionada = null;
                          oficinaSeleccionada = null;
                          filtroCiudades = _todasLasSucursales
                              .where(
                                (s) => s['regional'] == regionalSeleccionada,
                              )
                              .map((s) => s['ciudad'].toString())
                              .toSet()
                              .toList();
                        });
                      },
                    ),
                    if (rolSeleccionado <= 4 && filtroCiudades.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: filtroCiudades.contains(ciudadSeleccionada)
                            ? ciudadSeleccionada
                            : null,
                        dropdownColor: const Color(0xFF0F172A),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Ciudad Asignada",
                        ),
                        items: filtroCiudades
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (val) {
                          setStateDialog(() {
                            ciudadSeleccionada = val;
                            oficinaSeleccionada = null;
                            filtroOficinas = _todasLasSucursales
                                .where((s) => s['ciudad'] == ciudadSeleccionada)
                                .map((s) => s['nombre'].toString())
                                .toSet()
                                .toList();
                          });
                        },
                      ),
                    if (rolSeleccionado == 3 && filtroOficinas.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: filtroOficinas.contains(oficinaSeleccionada)
                            ? oficinaSeleccionada
                            : null,
                        dropdownColor: const Color(0xFF0F172A),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Oficina / Agencia",
                        ),
                        items: filtroOficinas
                            .map(
                              (o) => DropdownMenuItem(value: o, child: Text(o)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setStateDialog(() => oficinaSeleccionada = val),
                      ),
                  ],
                ),
              ),
              actions: [
                if (cargando)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(color: Colors.blue),
                  )
                else ...[
                  // --- BOTÓN DE ELIMINAR DE RAÍZ EN FIRESTORE ---
                  TextButton(
                    onPressed: () async {
                      setStateDialog(() => cargando = true);
                      try {
                        await FirebaseFirestore.instance
                            .collection('usuarios')
                            .doc(docId)
                            .delete();
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        setStateDialog(() => cargando = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("ERROR AL ELIMINAR: $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text(
                      "ELIMINAR",
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "CANCELAR",
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () async {
                      if (nombreCtrl.text.isEmpty) return;
                      setStateDialog(() => cargando = true);
                      try {
                        await FirebaseFirestore.instance
                            .collection('usuarios')
                            .doc(docId)
                            .update({
                              'nombre': nombreCtrl.text.trim().toUpperCase(),
                              'rol': rolSeleccionado,
                              'regional': regionalSeleccionada,
                              'ciudad': ciudadSeleccionada ?? '',
                              'oficina': oficinaSeleccionada ?? '',
                              'activo': activo,
                            });
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        setStateDialog(() => cargando = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("ERROR: $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text("ACTUALIZAR"),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  void _mostrarDialogoCrear() {
    final nombreCtrl = TextEditingController();
    final correoCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    int rolSeleccionado = 3;
    String regionalSeleccionada = _regionales.first;
    String? ciudadSeleccionada;
    String? oficinaSeleccionada;
    bool cargando = false;

    _actualizarCiudades(regionalSeleccionada);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              backgroundColor: const Color(0xFF0F172A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: Colors.amber),
              ),
              title: const Text(
                "NUEVO USUARIO",
                style: TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nombreCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Nombre Completo",
                      ),
                    ),
                    TextField(
                      controller: correoCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Correo Institucional",
                      ),
                    ),
                    TextField(
                      controller: passCtrl,
                      style: const TextStyle(color: Colors.amber),
                      decoration: const InputDecoration(
                        labelText: "Contraseña de Acceso",
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<int>(
                      value: rolSeleccionado,
                      dropdownColor: const Color(0xFF0F172A),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Nivel de Acceso",
                      ),
                      items: _roles.entries
                          .map(
                            (e) => DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (val) =>
                          setStateDialog(() => rolSeleccionado = val!),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: regionalSeleccionada,
                      dropdownColor: const Color(0xFF0F172A),
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(
                        labelText: "Macro Regional",
                      ),
                      items: _regionales
                          .map(
                            (r) => DropdownMenuItem(value: r, child: Text(r)),
                          )
                          .toList(),
                      onChanged: (val) {
                        setStateDialog(() {
                          regionalSeleccionada = val!;
                          ciudadSeleccionada = null;
                          oficinaSeleccionada = null;
                        });
                        _actualizarCiudades(regionalSeleccionada);
                      },
                    ),
                    if (rolSeleccionado <= 4 && _ciudadesDisponibles.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value: _ciudadesDisponibles.contains(ciudadSeleccionada)
                            ? ciudadSeleccionada
                            : null,
                        dropdownColor: const Color(0xFF0F172A),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Ciudad Asignada",
                        ),
                        items: _ciudadesDisponibles
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                        onChanged: (val) {
                          setStateDialog(() {
                            ciudadSeleccionada = val;
                            oficinaSeleccionada = null;
                          });
                          _actualizarOficinas(ciudadSeleccionada!);
                        },
                      ),
                    if (rolSeleccionado == 3 && _oficinasDisponibles.isNotEmpty)
                      DropdownButtonFormField<String>(
                        value:
                            _oficinasDisponibles.contains(oficinaSeleccionada)
                            ? oficinaSeleccionada
                            : null,
                        dropdownColor: const Color(0xFF0F172A),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Oficina / Agencia",
                        ),
                        items: _oficinasDisponibles
                            .map(
                              (o) => DropdownMenuItem(value: o, child: Text(o)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setStateDialog(() => oficinaSeleccionada = val),
                      ),
                  ],
                ),
              ),
              actions: [
                if (cargando)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(color: Colors.amber),
                  )
                else ...[
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "CANCELAR",
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () async {
                      if (correoCtrl.text.isEmpty ||
                          passCtrl.text.isEmpty ||
                          nombreCtrl.text.isEmpty)
                        return;
                      setStateDialog(() => cargando = true);
                      try {
                        FirebaseApp tempApp;
                        try {
                          tempApp = Firebase.app('tempReg');
                        } catch (e) {
                          tempApp = await Firebase.initializeApp(
                            name: 'tempReg',
                            options: Firebase.app().options,
                          );
                        }
                        UserCredential cred =
                            await FirebaseAuth.instanceFor(
                              app: tempApp,
                            ).createUserWithEmailAndPassword(
                              email: correoCtrl.text.trim(),
                              password: passCtrl.text.trim(),
                            );
                        await FirebaseFirestore.instance
                            .collection('usuarios')
                            .doc(cred.user!.uid)
                            .set({
                              'nombre': nombreCtrl.text.trim().toUpperCase(),
                              'correo': correoCtrl.text.trim().toLowerCase(),
                              'rol': rolSeleccionado,
                              'regional': regionalSeleccionada,
                              'ciudad': ciudadSeleccionada ?? '',
                              'oficina': oficinaSeleccionada ?? '',
                              'activo': true,
                            });
                        await tempApp.delete();
                        if (mounted) Navigator.pop(context);
                      } catch (e) {
                        setStateDialog(() => cargando = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("ERROR: $e"),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: const Text("AUTORIZAR USUARIO"),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    List<String> tabsActivos = _generarTabs();

    return CinematicScaffold(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  "GESTIÓN DE USUARIOS",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(width: 20),

                Expanded(
                  child: Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: TextField(
                      onChanged: (val) =>
                          setState(() => _searchQuery = val.toLowerCase()),
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: "Buscar por nombre o correo...",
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
                ),
                const SizedBox(width: 15),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.purple.withOpacity(0.5)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      dropdownColor: const Color(0xFF0F172A),
                      value: _agrupacion,
                      icon: const Icon(Icons.filter_list, color: Colors.purple),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'REGIONAL',
                          child: Text("Agrupar: MACRO REGIONAL"),
                        ),
                        DropdownMenuItem(
                          value: 'CIUDAD',
                          child: Text("Agrupar: CIUDAD"),
                        ),
                        DropdownMenuItem(
                          value: 'ROL',
                          child: Text("Agrupar: TIPO DE ROL"),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _agrupacion = val!;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(width: 15),
                ElevatedButton.icon(
                  icon: const Icon(Icons.upload_file, color: Colors.white),
                  label: const Text("CARGA MASIVA"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.withOpacity(0.2),
                    foregroundColor: Colors.blue,
                    side: const BorderSide(color: Colors.blue),
                  ),
                  onPressed: _mostrarDialogoCargaMasiva,
                ),
                const SizedBox(width: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add, color: Colors.black),
                  label: const Text(
                    "NUEVO USUARIO",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: _mostrarDialogoCrear,
                ),
              ],
            ),
          ),

          Expanded(
            child: DefaultTabController(
              key: ValueKey(_agrupacion),
              length: tabsActivos.length,
              child: Column(
                children: [
                  TabBar(
                    isScrollable: true,
                    indicatorColor: Colors.amber,
                    labelColor: Colors.amber,
                    unselectedLabelColor: Colors.white54,
                    tabs: tabsActivos.map((r) => Tab(text: r)).toList(),
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('usuarios')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData)
                          return const Center(
                            child: CircularProgressIndicator(),
                          );

                        return TabBarView(
                          children: tabsActivos.map((tabName) {
                            var usuariosFiltrados = snapshot.data!.docs.where((
                              doc,
                            ) {
                              var data = doc.data() as Map<String, dynamic>;

                              bool coincideTab = false;
                              if (tabName == 'TODOS') {
                                coincideTab = true;
                              } else if (_agrupacion == 'REGIONAL') {
                                coincideTab = data['regional'] == tabName;
                              } else if (_agrupacion == 'CIUDAD') {
                                coincideTab = data['ciudad'] == tabName;
                              } else if (_agrupacion == 'ROL') {
                                String nombreRol = _roles[data['rol']] ?? '';
                                if (tabName == 'Gerencias') {
                                  coincideTab = nombreRol.contains('Gerencia');
                                } else {
                                  coincideTab = nombreRol == tabName;
                                }
                              }

                              bool coincideBusqueda =
                                  _searchQuery.isEmpty ||
                                  data['nombre']
                                      .toString()
                                      .toLowerCase()
                                      .contains(_searchQuery) ||
                                  data['correo']
                                      .toString()
                                      .toLowerCase()
                                      .contains(_searchQuery);
                              return coincideTab && coincideBusqueda;
                            }).toList();

                            if (usuariosFiltrados.isEmpty) {
                              return const Center(
                                child: Text(
                                  "NO HAY DATOS EN ESTA CATEGORÍA",
                                  style: TextStyle(
                                    color: Colors.white30,
                                    letterSpacing: 2,
                                  ),
                                ),
                              );
                            }

                            return ListView.builder(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 10,
                              ),
                              itemCount: usuariosFiltrados.length,
                              itemBuilder: (context, index) {
                                var docId = usuariosFiltrados[index].id;
                                var data =
                                    usuariosFiltrados[index].data()
                                        as Map<String, dynamic>;
                                bool inactivo = data['activo'] == false;

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 15),
                                  child: Opacity(
                                    opacity: inactivo ? 0.4 : 1.0,
                                    child: CinematicCard(
                                      onTap: () =>
                                          _mostrarDialogoEditar(docId, data),
                                      child: Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Row(
                                          children: [
                                            Icon(
                                              inactivo
                                                  ? Icons.person_off
                                                  : Icons.person,
                                              color: inactivo
                                                  ? Colors.red
                                                  : Colors.amber,
                                            ),
                                            const SizedBox(width: 20),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    data['nombre'],
                                                    style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16,
                                                      decoration: inactivo
                                                          ? TextDecoration
                                                                .lineThrough
                                                          : null,
                                                    ),
                                                  ),
                                                  Text(
                                                    data['correo'],
                                                    style: const TextStyle(
                                                      color: Colors.white54,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 4,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue
                                                        .withOpacity(0.2),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                    border: Border.all(
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    _roles[data['rol']] ??
                                                        'Desconocido',
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      color: Colors.blue,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  "${data['regional']} ${data['ciudad'].isNotEmpty ? '- ${data['ciudad']}' : ''} ${data['oficina'].isNotEmpty ? '- ${data['oficina']}' : ''}",
                                                  style: const TextStyle(
                                                    color: Colors.amber,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(width: 15),
                                            const Icon(
                                              Icons.edit,
                                              color: Colors.white24,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        );
                      },
                    ),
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
