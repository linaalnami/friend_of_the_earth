import 'package:firebase_auth/firebase_auth.dart' as auth;
import 'user_service.dart';
import '../models/user.dart';

class AuthService {
  final auth.FirebaseAuth _firebaseAuth = auth.FirebaseAuth.instance;
  final UserService _userService = UserService();

  // Get current user
  String? get currentUserId => _firebaseAuth.currentUser?.uid;

  // Stream of auth state changes
  Stream<auth.User?> get authStateChanges => _firebaseAuth.authStateChanges();

  // Sign Up
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
    required String location,
  }) async {
    try {
      final auth.UserCredential userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Create user document in Firestore
        final newUser = User(
          id: userCredential.user!.uid,
          name: name,
          email: email,
          location: location,
          role: 'user', // Default role
          joinedAt: DateTime.now(),
        );

        await _userService.createUser(newUser);
        return newUser;
      }
    } on auth.FirebaseAuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      throw Exception('An error occurred during registration.');
    }
    return null;
  }

  // Sign In
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final auth.UserCredential userCredential =
          await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user != null) {
        // Fetch user data from Firestore
        final user = await _userService.getUser(userCredential.user!.uid);
        if (user != null && user.isBlocked) {
          await signOut();
          throw Exception('Your account is blocked. Please contact support.');
        }
        return user;
      }
    } on auth.FirebaseAuthException catch (e) {
      throw Exception(e.message);
    } catch (e) {
      rethrow;
    }
    return null;
  }

  // Sign Out
  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }
}
