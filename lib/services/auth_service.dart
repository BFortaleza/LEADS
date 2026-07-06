import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser;

  // Empezamos cargando para que no muestre el login de golpe
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  AuthService() {
    _verificarSesionActiva();
  }

  // MAGIA DE RECUPERACIÓN DE SESIÓN (SOLUCIONA EL F5)
  Future<void> _verificarSesionActiva() async {
    _auth.authStateChanges().listen((User? user) async {
      if (user != null) {
        try {
          DocumentSnapshot doc = await _db
              .collection('usuarios')
              .doc(user.uid)
              .get();
          if (doc.exists) {
            _currentUser = UserModel.fromMap(
              doc.data() as Map<String, dynamic>,
              doc.id,
            );
          }
        } catch (e) {
          _currentUser = null;
        }
      } else {
        _currentUser = null;
      }
      _setLoading(false);
    });
  }

  Future<String?> login(String email, String password) async {
    _setLoading(true);
    try {
      UserCredential cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      DocumentSnapshot doc = await _db
          .collection('usuarios')
          .doc(cred.user!.uid)
          .get();

      if (doc.exists) {
        _currentUser = UserModel.fromMap(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
        if (!_currentUser!.activo) {
          await logout();
          return "USUARIO INACTIVO. CONTACTE AL ADMINISTRADOR.";
        }
      } else {
        if (email.trim().toLowerCase() == 'admin@bancofortaleza.com') {
          await _crearAdminMaestro(cred.user!.uid, email);
        } else {
          await logout();
          return "USUARIO NO REGISTRADO EN LA BASE DE DATOS.";
        }
      }

      _setLoading(false);
      return null;
    } on FirebaseAuthException catch (e) {
      _setLoading(false);
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        return "CREDENCIALES INCORRECTAS.";
      }
      return "ERROR DE AUTENTICACIÓN: ${e.code}";
    } catch (e) {
      _setLoading(false);
      return "ERROR DE CONEXIÓN.";
    }
  }

  Future<void> _crearAdminMaestro(String uid, String email) async {
    Map<String, dynamic> adminData = {
      'nombre': 'ADMINISTRADOR SUPREMO',
      'correo': email,
      'rol': 7,
      'regional': '',
      'ciudad': '',
      'oficina': '',
      'activo': true,
    };
    await _db.collection('usuarios').doc(uid).set(adminData);
    _currentUser = UserModel.fromMap(adminData, uid);
  }

  Future<void> logout() async {
    await _auth.signOut();
    _currentUser = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
