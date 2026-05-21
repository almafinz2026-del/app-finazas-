import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  static bool get isFirebaseInitialized => Firebase.apps.isNotEmpty;

  /// Stream del estado de sesión
  static Stream<User?> get authStateChanges {
    if (!isFirebaseInitialized) return Stream.value(null);
    return _auth.authStateChanges();
  }

  /// Usuario actual
  static User? get currentUser {
    if (!isFirebaseInitialized) return null;
    return _auth.currentUser;
  }

  /// Iniciar sesión con email y contraseña
  static Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  /// Registrarse con email y contraseña
  static Future<UserCredential> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    if (displayName != null && displayName.isNotEmpty) {
      await cred.user?.updateDisplayName(displayName.trim());
    }
    return cred;
  }

  /// Cerrar sesión
  static Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  /// Iniciar sesión con Google
  static Future<UserCredential?> signInWithGoogle() async {
    // Iniciar flujo de Google Sign-In
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    
    // Si el usuario cancela la ventana de Google
    if (googleUser == null) {
      return null;
    }

    // Obtener detalles de autenticación de la cuenta de Google
    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

    // Crear una credencial para Firebase
    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    // Autenticar en Firebase con la credencial
    return await _auth.signInWithCredential(credential);
  }

  /// Enviar correo de restablecimiento de contraseña
  static Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  /// Texto de error amigable en español
  static String friendlyError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No existe una cuenta con este correo.';
      case 'wrong-password':
        return 'Contraseña incorrecta. Inténtalo de nuevo.';
      case 'email-already-in-use':
        return 'Este correo ya está en uso. Intenta iniciar sesión.';
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'weak-password':
        return 'La contraseña es muy débil (mínimo 6 caracteres).';
      case 'user-disabled':
        return 'Esta cuenta ha sido deshabilitada.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera un momento.';
      case 'network-request-failed':
        return 'Sin conexión a internet. Conéctate e inténtalo de nuevo.';
      case 'configuration-not-found':
      case 'operation-not-allowed':
        return 'Autenticación deshabilitada en Firebase. Debes habilitar "Correo/Contraseña" o "Google" en la consola de Firebase y darle a "Guardar".';
      case 'account-exists-with-different-credential':
        return 'Ya existe una cuenta con este correo usando otro método de inicio de sesión.';
      case 'invalid-credential':
        return 'Credenciales inválidas. Inténtalo de nuevo.';
      default:
        return 'Error: $code';
    }
  }
}
