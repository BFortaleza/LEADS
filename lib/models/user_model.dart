class UserModel {
  final String uid;
  final String nombre;
  final String correo;
  final int rol;
  final String regional;
  final String ciudad;
  final String oficina;
  final bool activo;

  UserModel({
    required this.uid,
    required this.nombre,
    required this.correo,
    required this.rol,
    required this.regional,
    required this.ciudad,
    required this.oficina,
    required this.activo,
  });

  // Convierte el documento de Firestore a un Objeto Dart
  factory UserModel.fromMap(Map<String, dynamic> data, String documentId) {
    return UserModel(
      uid: documentId,
      nombre: data['nombre'] ?? '',
      correo: data['correo'] ?? '',
      rol: data['rol'] ?? 0,
      regional: data['regional'] ?? '',
      ciudad: data['ciudad'] ?? '',
      oficina: data['oficina'] ?? '',
      activo: data['activo'] ?? false,
    );
  }
}
