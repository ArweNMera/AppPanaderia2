import 'dart:async'; // <-- Importar Timer
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geoflutterfire2/geoflutterfire2.dart'; // <-- Importar Geoflutterfire
import '../services/firebase_location_service.dart'; // <-- Importar servicio de ubicación

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GeoFlutterFire _geo = GeoFlutterFire(); // <-- Inicializar GeoFlutterFire

  User? _user;
  String? _userRole;
  List<String> _favorites = [];
  bool _isLoading = false;
  
  // --- CAMPOS DE GEOLOCALIZACIÓN AÑADIDOS ---
  bool _showLocation = true; // Privacidad
  Timer? _locationTimer; // Timer para actualizar la ubicación

  User? get user => _user;
  String? get userRole => _userRole;
  bool get isAuthenticated => _user != null;
  bool get isAdmin => _userRole == 'admin';
  List<String> get favorites => _favorites;
  bool get isLoading => _isLoading;
  bool get showLocation => _showLocation;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _isLoading = true;
    notifyListeners();

    if (user == null) {
      _user = null;
      _userRole = null;
      _favorites = [];
      _showLocation = true;
      _stopLocationUpdates(); // Detener timer al cerrar sesión
    } else {
      _user = user;
      await _fetchUserData(user.uid);
      _startLocationUpdates(); // Iniciar timer al iniciar sesión
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        _userRole = doc.data()?['role'];
        _favorites = List<String>.from(doc.data()?['favorites'] ?? []);
        _showLocation = doc.data()?['showLocation'] ?? true;
        // (El campo 'compartirUbicacion' de la guía lo llamamos 'showLocation' aquí)
      } else {
        _userRole = 'user';
        await _firestore.collection('users').doc(uid).set({
          'email': _user!.email,
          'role': 'user',
          'favorites': [],
          'showLocation': true,
        }, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint("Error al cargar datos de usuario: $e");
      _userRole = 'user';
    }
  }

  // --- FUNCIÓN QUE FALTABA ---
  void _startLocationUpdates() {
    if (_locationTimer != null) _locationTimer!.cancel(); // Cancela timer anterior
    if (_user == null || !_showLocation || isAdmin) return; // Admins no comparten ubicación

    // Función anónima para ejecutar el servicio
    final update = () {
       if (_user != null && _showLocation) {
         // (Usamos el servicio que ya creaste)
         FirebaseLocationService.actualizarUbicacion(_user!.uid, 'cliente');
       } else {
         _locationTimer?.cancel();
       }
    };
    
    update(); // Actualiza la ubicación inmediatamente
    _locationTimer = Timer.periodic(const Duration(seconds: 15), (timer) => update());
  }

  // --- FUNCIÓN QUE FALTABA ---
  void _stopLocationUpdates() {
    _locationTimer?.cancel();
    if (_user != null) {
      FirebaseLocationService.borrarUbicacion(_user!.uid, 'cliente');
    }
  }

  // --- FUNCIÓN QUE FALTABA (RENOMBRADA) ---
  // La guía la llamaba 'toggleCompartirUbicacion', la alineamos con 'showLocation'
  Future<void> toggleShowLocation(bool value) async {
    if (_user == null) return;
    _showLocation = value;
    notifyListeners();

    await _firestore.collection('users').doc(_user!.uid).update({
      'showLocation': value,
    });

    if (value) {
      _startLocationUpdates(); // Iniciar seguimiento
    } else {
      _stopLocationUpdates(); // Detener y borrar ubicación
    }
  }

  // --- FUNCIÓN QUE HOME_SCREEN.DART ESTÁ LLAMANDO ---
  // Esta es la función que tu home_screen busca.
  // Simplemente llama a _startLocationUpdates para refrescar la ubicación.
  Future<void> updateUserLocation() async {
    _startLocationUpdates();
  }

  // --- RESTO DE TUS FUNCIONES (login, register, logout, favorites) ---
  Future<void> toggleFavorite(String productoId) async {
    if (_user == null) return;
    if (_favorites.contains(productoId)) {
      _favorites.remove(productoId);
    } else {
      _favorites.add(productoId);
    }
    notifyListeners();
    await _firestore.collection('users').doc(_user!.uid).update({
      'favorites': _favorites,
    });
  }

  bool isFavorite(String productoId) {
    return _favorites.contains(productoId);
  }

  Future<String?> login(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<String?> register(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'email': email,
        'role': 'user',
        'favorites': [],
        'showLocation': true,
      });
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}