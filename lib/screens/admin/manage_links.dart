import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/cinematic_theme.dart';

class ManageLinksScreen extends StatefulWidget {
  const ManageLinksScreen({super.key});

  @override
  State<ManageLinksScreen> createState() => _ManageLinksScreenState();
}

class _ManageLinksScreenState extends State<ManageLinksScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _masivoCtrl = TextEditingController();
  late TabController _tabController;
  bool _cargando = false;
  String _busquedaSucursal = "";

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

  final List<String> _regionales = [
    'TODAS',
    'OCCIDENTE',
    'CENTRO',
    'ORIENTE',
    'NACIONAL',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _masivoCtrl.dispose();
    super.dispose();
  }

  // DIÁLOGO PARA CREAR/EDITAR MÓDULOS O REPORTES
  void _mostrarDialogoModuloMaestro({
    String? docId,
    Map<String, dynamic>? currentData,
    required String coleccion,
  }) {
    final tituloCtrl = TextEditingController(
      text: currentData?['titulo'] ?? '',
    );
    final subCtrl = TextEditingController(
      text: currentData?['subtitulo'] ?? '',
    );
    final urlCtrl = TextEditingController(text: currentData?['url'] ?? '');

    String iconoSeleccionado = currentData?['icono'] ?? 'link';
    String colorSeleccionado = currentData?['color'] ?? 'blue';
    String tipoSeleccionado = currentData?['tipo'] ?? 'externo';
    String coleccionDestino = coleccion;
    String regionalFiltro = currentData?['filtro_regional'] ?? 'TODAS';

    List<int> rolesPermitidos = currentData != null
        ? List<int>.from(currentData['roles_permitidos'] ?? [])
        : [];
    bool guardando = false;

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
              title: Text(
                docId == null ? "NUEVO BOTÓN DEL SISTEMA" : "EDITAR BOTÓN",
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // SELECTOR DE UBICACIÓN (Solo al crear)
                      if (docId == null) ...[
                        const Text(
                          "UBICACIÓN DEL BOTÓN:",
                          style: TextStyle(
                            color: Colors.white54,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        DropdownButtonFormField<String>(
                          value: coleccionDestino,
                          dropdownColor: const Color(0xFF0F172A),
                          style: const TextStyle(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'enlaces_maestros',
                              child: Text("DASHBOARD PRINCIPAL"),
                            ),
                            DropdownMenuItem(
                              value: 'enlaces_reportes',
                              child: Text("REPORTES (VISTA DE SUCURSALES)"),
                            ),
                          ],
                          onChanged: (val) =>
                              setStateDialog(() => coleccionDestino = val!),
                        ),
                        const SizedBox(height: 15),
                      ],

                      TextField(
                        controller: tituloCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Título del Botón",
                        ),
                      ),
                      TextField(
                        controller: subCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Subtítulo descriptivo",
                        ),
                      ),

                      if (tipoSeleccionado == 'externo')
                        TextField(
                          controller: urlCtrl,
                          style: const TextStyle(color: Colors.amber),
                          decoration: const InputDecoration(
                            labelText: "Link de destino (URL)",
                          ),
                        ),

                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: iconoSeleccionado,
                              dropdownColor: const Color(0xFF0F172A),
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: "Icono",
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'share',
                                  child: Text("Redes / Compartir"),
                                ),
                                DropdownMenuItem(
                                  value: 'map',
                                  child: Text("Mapa / Sucursales"),
                                ),
                                DropdownMenuItem(
                                  value: 'transform',
                                  child: Text("Derivaciones / Cambio"),
                                ),
                                DropdownMenuItem(
                                  value: 'table_chart',
                                  child: Text("Reportes / Excel"),
                                ),
                                DropdownMenuItem(
                                  value: 'link',
                                  child: Text("Enlace Simple"),
                                ),
                                DropdownMenuItem(
                                  value: 'dashboard',
                                  child: Text("Dashboard Principal"),
                                ),
                              ],
                              onChanged: (val) => setStateDialog(
                                () => iconoSeleccionado = val!,
                              ),
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: colorSeleccionado,
                              dropdownColor: const Color(0xFF0F172A),
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: "Color",
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: 'blue',
                                  child: Text("Azul"),
                                ),
                                DropdownMenuItem(
                                  value: 'green',
                                  child: Text("Verde"),
                                ),
                                DropdownMenuItem(
                                  value: 'amber',
                                  child: Text("Dorado"),
                                ),
                                DropdownMenuItem(
                                  value: 'purple',
                                  child: Text("Púrpura"),
                                ),
                                DropdownMenuItem(
                                  value: 'orange',
                                  child: Text("Naranja"),
                                ),
                                DropdownMenuItem(
                                  value: 'red',
                                  child: Text("Rojo"),
                                ),
                              ],
                              onChanged: (val) => setStateDialog(
                                () => colorSeleccionado = val!,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        "VISIBILIDAD: ¿QUIÉN PUEDE VER ESTE BOTÓN?",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _roles.entries.map((e) {
                          bool seleccionado = rolesPermitidos.contains(e.key);
                          return FilterChip(
                            label: Text(
                              e.value,
                              style: TextStyle(
                                fontSize: 10,
                                color: seleccionado
                                    ? Colors.black
                                    : Colors.white,
                              ),
                            ),
                            selected: seleccionado,
                            selectedColor: Colors.amber,
                            backgroundColor: Colors.white12,
                            onSelected: (val) {
                              setStateDialog(() {
                                if (val)
                                  rolesPermitidos.add(e.key);
                                else
                                  rolesPermitidos.remove(e.key);
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      const Text(
                        "RESTRICCIÓN POR REGIÓN (OPCIONAL):",
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: regionalFiltro,
                        dropdownColor: const Color(0xFF0F172A),
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: "Solo visible para la Macro Regional:",
                        ),
                        items: _regionales
                            .map(
                              (r) => DropdownMenuItem(value: r, child: Text(r)),
                            )
                            .toList(),
                        onChanged: (val) =>
                            setStateDialog(() => regionalFiltro = val!),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                if (guardando)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(color: Colors.blue),
                  )
                else ...[
                  if (docId != null && tipoSeleccionado != 'interno')
                    TextButton(
                      onPressed: () async {
                        setStateDialog(() => guardando = true);
                        await FirebaseFirestore.instance
                            .collection(coleccionDestino)
                            .doc(docId)
                            .delete();
                        if (mounted) Navigator.pop(context);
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
                      if (tituloCtrl.text.isEmpty || rolesPermitidos.isEmpty)
                        return;
                      setStateDialog(() => guardando = true);

                      Map<String, dynamic> dataGuardar = {
                        'titulo': tituloCtrl.text.trim().toUpperCase(),
                        'subtitulo': subCtrl.text.trim().toUpperCase(),
                        'url': urlCtrl.text.trim(),
                        'icono': iconoSeleccionado,
                        'color': colorSeleccionado,
                        'tipo': tipoSeleccionado,
                        'roles_permitidos': rolesPermitidos,
                        'filtro_regional': regionalFiltro,
                      };

                      if (docId == null) {
                        await FirebaseFirestore.instance
                            .collection(coleccionDestino)
                            .add(dataGuardar);
                      } else {
                        await FirebaseFirestore.instance
                            .collection(coleccionDestino)
                            .doc(docId)
                            .update(dataGuardar);
                      }

                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text(
                      "GUARDAR",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  // DIÁLOGO EXCLUSIVO PARA EDITAR EL LINK DE UNA SUCURSAL
  void _editarLinkSucursal(String docId, String nombre, String urlActual) {
    final urlCtrl = TextEditingController(text: urlActual);
    bool actualizando = false;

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
              title: Text(
                "EDITAR LINK: $nombre",
                style: const TextStyle(
                  color: Colors.blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              content: TextField(
                controller: urlCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: "URL del Excel o Sistema",
                  labelStyle: TextStyle(color: Colors.white54),
                ),
              ),
              actions: [
                if (actualizando)
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: CircularProgressIndicator(color: Colors.blue),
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
                      setStateDialog(() => actualizando = true);
                      await FirebaseFirestore.instance
                          .collection('sucursales')
                          .doc(docId)
                          .update({'url': urlCtrl.text.trim()});
                      if (mounted) Navigator.pop(context);
                    },
                    child: const Text(
                      "GUARDAR CAMBIOS",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  // PROCESAR CARGA MASIVA DESDE EXCEL
  void _procesarCargaMasiva() async {
    if (_masivoCtrl.text.trim().isEmpty) return;
    setState(() => _cargando = true);

    List<String> filas = _masivoCtrl.text.split('\n');
    int procesados = 0;

    try {
      final batch = FirebaseFirestore.instance.batch();
      final collection = FirebaseFirestore.instance.collection('sucursales');

      for (String fila in filas) {
        if (fila.trim().isEmpty) continue;
        List<String> columnas = fila.split('\t');
        if (columnas.length >= 4) {
          String regional = columnas[0].trim().toUpperCase();
          String ciudad = columnas[1].trim().toUpperCase();
          String oficina = columnas[2].trim().toUpperCase();
          String link = columnas[3].trim();

          DocumentReference docRef = collection.doc(
            oficina.replaceAll(' ', '_'),
          );
          batch.set(docRef, {
            'regional': regional,
            'ciudad': ciudad,
            'nombre': oficina,
            'url': link,
          }, SetOptions(merge: true));
          procesados++;
        }
      }

      await batch.commit();
      setState(() {
        _cargando = false;
        _masivoCtrl.clear();
      });
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("ÉXITO: $procesados SUCURSALES CARGADAS"),
            backgroundColor: Colors.green,
          ),
        );
    } catch (e) {
      setState(() => _cargando = false);
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("ERROR: $e"), backgroundColor: Colors.red),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  "MÓDULOS Y ENLACES",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const Spacer(),

                // BOTÓN PARA CREAR MÓDULOS MAESTROS O REPORTES
                ElevatedButton.icon(
                  icon: const Icon(Icons.add, color: Colors.black),
                  label: const Text(
                    "NUEVO BOTÓN / REPORTE",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => _mostrarDialogoModuloMaestro(
                    coleccion: 'enlaces_maestros',
                  ),
                ),
              ],
            ),
          ),

          TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: Colors.blue,
            labelColor: Colors.blue,
            unselectedLabelColor: Colors.white54,
            tabs: const [
              Tab(text: "CONFIGURAR BOTONES (DASHBOARD Y REPORTES)"),
              Tab(text: "EDITAR LINKS INDIVIDUALES DE SUCURSALES"),
              Tab(text: "CARGA MASIVA DE SUCURSALES (EXCEL)"),
            ],
          ),
          const SizedBox(height: 10),

          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // ==========================================
                // PESTAÑA 1: CONFIGURAR BOTONES Y REPORTES
                // ==========================================
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "BOTONES DEL DASHBOARD PRINCIPAL",
                        style: TextStyle(
                          color: Colors.white54,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(color: Colors.white12),
                      const SizedBox(height: 10),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('enlaces_maestros')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData)
                            return const CircularProgressIndicator();
                          if (snapshot.data!.docs.isEmpty)
                            return const Text(
                              "No hay botones principales configurados.",
                              style: TextStyle(color: Colors.white24),
                            );

                          return Column(
                            children: snapshot.data!.docs.map((doc) {
                              var data = doc.data() as Map<String, dynamic>;
                              return GlowingButton(
                                compact: true,
                                title: data['titulo'],
                                subtitle: data['tipo'] == 'interno'
                                    ? "MÓDULO INTERNO DEL SISTEMA (Abre Vista de Sucursales)"
                                    : data['url'],
                                icon: _getIcon(data['icono'] ?? 'dashboard'),
                                color: _getColor(data['color'] ?? 'blue'),
                                showEdit: true,
                                onTap: () {},
                                onEdit: () => _mostrarDialogoModuloMaestro(
                                  docId: doc.id,
                                  currentData: data,
                                  coleccion: 'enlaces_maestros',
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      const SizedBox(height: 30),
                      const Text(
                        "BOTONES DE REPORTES (VISTA INTERNA DE SUCURSALES)",
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(color: Colors.white12),
                      const SizedBox(height: 10),
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('enlaces_reportes')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData)
                            return const CircularProgressIndicator();
                          if (snapshot.data!.docs.isEmpty)
                            return const Text(
                              "No hay reportes configurados.",
                              style: TextStyle(color: Colors.white24),
                            );

                          return Column(
                            children: snapshot.data!.docs.map((doc) {
                              var data = doc.data() as Map<String, dynamic>;
                              return GlowingButton(
                                compact: true,
                                title: data['titulo'],
                                subtitle: data['url'] ?? '',
                                icon: _getIcon(data['icono'] ?? 'table_chart'),
                                color: _getColor(data['color'] ?? 'amber'),
                                showEdit: true,
                                onTap: () {},
                                onEdit: () => _mostrarDialogoModuloMaestro(
                                  docId: doc.id,
                                  currentData: data,
                                  coleccion: 'enlaces_reportes',
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // ==========================================
                // PESTAÑA 2: EDITAR LINKS INDIVIDUALES Y CREAR
                // ==========================================
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white12),
                              ),
                              child: TextField(
                                onChanged: (val) => setState(
                                  () => _busquedaSucursal = val.toLowerCase(),
                                ),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                ),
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
                          ),
                          const SizedBox(width: 15),

                          // BOTÓN NUEVA SUCURSAL MANUAL
                          ElevatedButton.icon(
                            icon: const Icon(
                              Icons.add_business,
                              color: Colors.white,
                            ),
                            label: const Text(
                              "NUEVA SUCURSAL",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.withOpacity(0.2),
                              foregroundColor: Colors.blue,
                              side: const BorderSide(color: Colors.blue),
                            ),
                            onPressed: () {
                              final nomCtrl = TextEditingController();
                              final regCtrl = TextEditingController();
                              final ciuCtrl = TextEditingController();
                              final linkCtrl = TextEditingController();
                              showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  backgroundColor: const Color(0xFF0F172A),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: const BorderSide(color: Colors.blue),
                                  ),
                                  title: const Text(
                                    "CREAR SUCURSAL MANUAL",
                                    style: TextStyle(color: Colors.blue),
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      TextField(
                                        controller: nomCtrl,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        decoration: const InputDecoration(
                                          labelText:
                                              "Nombre Oficina (Ej: AGENCIA CENTRAL)",
                                        ),
                                      ),
                                      TextField(
                                        controller: regCtrl,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        decoration: const InputDecoration(
                                          labelText:
                                              "Macro Regional (Ej: OCCIDENTE)",
                                        ),
                                      ),
                                      TextField(
                                        controller: ciuCtrl,
                                        style: const TextStyle(
                                          color: Colors.white,
                                        ),
                                        decoration: const InputDecoration(
                                          labelText: "Ciudad (Ej: LA PAZ)",
                                        ),
                                      ),
                                      TextField(
                                        controller: linkCtrl,
                                        style: const TextStyle(
                                          color: Colors.amber,
                                        ),
                                        decoration: const InputDecoration(
                                          labelText:
                                              "URL del Documento (Excel/Sheet)",
                                        ),
                                      ),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx),
                                      child: const Text(
                                        "CANCELAR",
                                        style: TextStyle(color: Colors.white54),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () async {
                                        if (nomCtrl.text.isEmpty) return;
                                        await FirebaseFirestore.instance
                                            .collection('sucursales')
                                            .doc(
                                              nomCtrl.text.trim().replaceAll(
                                                ' ',
                                                '_',
                                              ),
                                            )
                                            .set({
                                              'nombre': nomCtrl.text
                                                  .trim()
                                                  .toUpperCase(),
                                              'regional': regCtrl.text
                                                  .trim()
                                                  .toUpperCase(),
                                              'ciudad': ciuCtrl.text
                                                  .trim()
                                                  .toUpperCase(),
                                              'url': linkCtrl.text.trim(),
                                            });
                                        if (mounted) Navigator.pop(ctx);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.blue,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: const Text("GUARDAR SUCURSAL"),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('sucursales')
                            .snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData)
                            return const Center(
                              child: CircularProgressIndicator(),
                            );

                          var sucursalesFiltradas = snapshot.data!.docs.where((
                            doc,
                          ) {
                            var data = doc.data() as Map<String, dynamic>;
                            return data['nombre']
                                    .toString()
                                    .toLowerCase()
                                    .contains(_busquedaSucursal) ||
                                data['ciudad']
                                    .toString()
                                    .toLowerCase()
                                    .contains(_busquedaSucursal);
                          }).toList();

                          return ListView.builder(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 40,
                              vertical: 10,
                            ),
                            itemCount: sucursalesFiltradas.length,
                            itemBuilder: (context, index) {
                              var doc = sucursalesFiltradas[index];
                              var data = doc.data() as Map<String, dynamic>;
                              return Card(
                                color: Colors.black26,
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: const Icon(
                                    Icons.store,
                                    color: Colors.blue,
                                  ),
                                  title: Text(
                                    data['nombre'],
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  subtitle: Text(
                                    "${data['regional']} - ${data['ciudad']}\nLink: ${data['url']}",
                                    style: const TextStyle(
                                      color: Colors.white54,
                                      fontSize: 10,
                                    ),
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.amber,
                                    ),
                                    onPressed: () => _editarLinkSucursal(
                                      doc.id,
                                      data['nombre'],
                                      data['url'] ?? '',
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),

                // ==========================================
                // PESTAÑA 3: CARGA MASIVA SUCURSALES
                // ==========================================
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 20,
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "COPIA DESDE EXCEL: REGIONAL | CIUDAD | OFICINA | LINK",
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: TextField(
                          controller: _masivoCtrl,
                          maxLines: null,
                          expands: true,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontFamily: 'monospace',
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF0F172A),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          icon: _cargando
                              ? const CircularProgressIndicator(
                                  color: Colors.black,
                                )
                              : const Icon(
                                  Icons.upload_file,
                                  color: Colors.black,
                                ),
                          label: Text(
                            _cargando
                                ? "PROCESANDO..."
                                : "PROCESAR CARGA MASIVA",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.black,
                          ),
                          onPressed: _cargando ? null : _procesarCargaMasiva,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // FUNCIONES DE AYUDA DE DISEÑO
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
      case 'dashboard':
        return Icons.dashboard;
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
      case 'red':
        return Colors.redAccent;
      default:
        return Colors.blueGrey;
    }
  }
}
