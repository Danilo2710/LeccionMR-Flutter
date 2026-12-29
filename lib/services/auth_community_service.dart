import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../core/app_constants.dart';
import '../models/community_response.dart';

class AuthUserSummary {
  const AuthUserSummary({
    required this.uid,
    required this.displayName,
    required this.photoUrl,
  });

  final String uid;
  final String displayName;
  final String photoUrl;
}

class AuthCommunityService {
  bool _initialized = false;
  bool _googleInitialized = false;

  bool get isReady => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      if (Firebase.apps.isEmpty) {
        if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
          await Firebase.initializeApp();
        } else {
          await Firebase.initializeApp(
            options: LeccionConstants.fallbackWebFirebaseOptions,
          );
        }
      }
      _initialized = true;
    } catch (_) {
      try {
        if (Firebase.apps.isEmpty) {
          await Firebase.initializeApp(
            options: LeccionConstants.androidFirebaseOptions,
          );
        }
        _initialized = true;
      } catch (_) {
        _initialized = false;
      }
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: LeccionConstants.googleWebClientId,
    );
    _googleInitialized = true;
  }

  AuthUserSummary? get currentUser {
    if (!_initialized) return null;
    final u = FirebaseAuth.instance.currentUser;
    if (u == null) return null;
    return AuthUserSummary(
      uid: u.uid,
      displayName: u.displayName ?? 'Usuario',
      photoUrl: u.photoURL ?? '',
    );
  }

  Stream<AuthUserSummary?> authStateChanges() {
    if (!_initialized) return const Stream.empty();
    return FirebaseAuth.instance.authStateChanges().map((u) {
      if (u == null) return null;
      return AuthUserSummary(
        uid: u.uid,
        displayName: u.displayName ?? 'Usuario',
        photoUrl: u.photoURL ?? '',
      );
    });
  }

  Future<AuthUserSummary> signInWithGoogle() async {
    await initialize();
    if (!_initialized) {
      throw StateError('No se pudo inicializar Firebase en este dispositivo.');
    }
    await _ensureGoogleInitialized();

    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    String? accessToken;
    try {
      final authz = await account.authorizationClient.authorizationForScopes(
        const ['email', 'profile'],
      );
      accessToken = authz?.accessToken;
    } catch (_) {}

    if (idToken == null && accessToken == null) {
      throw StateError('Google no devolvió un token de autenticación válido.');
    }

    final credential = GoogleAuthProvider.credential(
      idToken: idToken,
      accessToken: accessToken,
    );
    final result = await FirebaseAuth.instance.signInWithCredential(credential);
    final user = result.user;
    if (user == null) {
      throw StateError('No se pudo completar el inicio de sesión.');
    }
    return AuthUserSummary(
      uid: user.uid,
      displayName: user.displayName ?? account.displayName ?? 'Usuario',
      photoUrl: user.photoURL ?? account.photoUrl ?? '',
    );
  }

  Future<void> signOut() async {
    try {
      if (_googleInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {}
    if (_initialized) {
      await FirebaseAuth.instance.signOut();
    }
  }

  Future<bool> publishResponse({
    required String identifier,
    required String responseText,
    required String questionTitle,
  }) async {
    if (!_initialized) {
      throw StateError('Servicio en línea no disponible.');
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Por favor, inicia sesión para publicar tu respuesta');
    }

    final db = FirebaseFirestore.instance;
    final snapshot = await db
        .collection('responses')
        .where('identifier', isEqualTo: identifier)
        .where('userId', isEqualTo: user.uid)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }

    final trimmed = responseText.trim();
    if (trimmed.isEmpty) {
      return false; // deleted existing response
    }

    final docId = '${user.uid}-$identifier';
    await db.collection('responses').doc(docId).set({
      'identifier': identifier,
      'questionTitle': questionTitle,
      'userId': user.uid,
      'userName': user.displayName ?? 'Usuario',
      'userPhoto': user.photoURL ?? '',
      'responseText': trimmed,
      'timestamp': FieldValue.serverTimestamp(),
    });
    return true;
  }

  Future<List<CommunityResponse>> loadResponses(String identifier) async {
    if (!_initialized) {
      throw StateError('Servicio en línea no disponible.');
    }
    final db = FirebaseFirestore.instance;
    final snapshot = await db
        .collection('responses')
        .where('identifier', isEqualTo: identifier)
        .orderBy('timestamp', descending: false)
        .get();

    return snapshot.docs
        .map((doc) => CommunityResponse.fromFirestore(doc.id, doc.data()))
        .toList(growable: false);
  }
}
