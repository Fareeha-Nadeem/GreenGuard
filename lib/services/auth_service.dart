import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // SIGN UP
  Future<Map<String, dynamic>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {

    try {

      print("🔄 Starting signup for: $email");

      // CREATE USER
      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      User? user = userCredential.user;

      if (user == null) {
        return {
          'success': false,
          'message': 'User creation failed.',
        };
      }

      print("✅ Firebase user created: ${user.uid}");

      // UPDATE DISPLAY NAME
      await user.updateDisplayName(name);

      // RELOAD USER
      await user.reload();

      // GET FRESH USER
      user = _auth.currentUser;

      if (user == null) {
        return {
          'success': false,
          'message': 'User reload failed.',
        };
      }

      // SAVE USER DATA TO FIRESTORE
      await _firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'fullName': name,
        'email': email.trim(),
        'photoUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'profileCompleted': false,
        'plants': [],
        'notifications': true,
      });

      print("✅ User data saved to Firestore");

      return {
        'success': true,
        'message': 'Account created successfully!',
        'user': user,
      };

    } on FirebaseAuthException catch (e) {

      print("❌ Firebase Auth Error: ${e.code}");

      String errorMessage = 'Signup failed';

      switch (e.code) {

        case 'email-already-in-use':
          errorMessage = 'This email is already registered.';
          break;

        case 'invalid-email':
          errorMessage = 'Please enter a valid email address.';
          break;

        case 'weak-password':
          errorMessage = 'Password must be at least 6 characters.';
          break;

        case 'network-request-failed':
          errorMessage = 'Please check your internet connection.';
          break;

        case 'operation-not-allowed':
          errorMessage =
          'Email/password signup is disabled.';
          break;

        default:
          errorMessage =
              e.message ?? 'An error occurred.';
      }

      return {
        'success': false,
        'message': errorMessage,
        'errorCode': e.code,
      };

    } catch (e) {

      print("❌ Unexpected Error: $e");

      return {
        'success': false,
        'message': 'Something went wrong. Please try again.',
      };
    }
  }

  // SIGN IN
  Future<Map<String, dynamic>> signIn(
      String email,
      String password,
      ) async {

    try {

      print("🔄 Starting login for: $email");

      UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      // RELOAD USER
      await userCredential.user?.reload();

      // GET FRESH USER
      final freshUser = _auth.currentUser;

      if (freshUser == null) {
        return {
          'success': false,
          'message': 'Login failed.',
        };
      }

      print("✅ Login successful: ${freshUser.uid}");

      return {
        'success': true,
        'message': 'Login successful!',
        'user': freshUser,
      };

    } on FirebaseAuthException catch (e) {

      print("❌ Login Error: ${e.code}");

      String errorMessage = 'Login failed';

      switch (e.code) {

        case 'user-not-found':
        case 'wrong-password':
          errorMessage = 'Invalid email or password.';
          break;

        case 'user-disabled':
          errorMessage = 'This account has been disabled.';
          break;

        case 'network-request-failed':
          errorMessage =
          'Please check your internet connection.';
          break;

        case 'invalid-email':
          errorMessage = 'Invalid email address.';
          break;

        default:
          errorMessage =
              e.message ?? 'An error occurred.';
      }

      return {
        'success': false,
        'message': errorMessage,
        'errorCode': e.code,
      };
    } catch (e) {

      print("❌ Unexpected Login Error: $e");

      return {
        'success': false,
        'message': 'Something went wrong.',
      };
    }
  }

  // GET CURRENT USER
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // AUTH STATE STREAM
  Stream<User?> authStateChanges() {
    return _auth.authStateChanges();
  }

  // SIGN OUT
  Future<void> signOut() async {

    try {

      print("🔄 Signing out...");

      await _auth.signOut();

      print("✅ Signed out successfully");

    } catch (e) {

      print("❌ Sign out error: $e");

      rethrow;
    }
  }
}