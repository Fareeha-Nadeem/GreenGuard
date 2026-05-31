import 'dart:io';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../models/plant_diagnosis.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    forceCodeForRefreshToken: true,
  );

  // =========================================================
  //  AUTH STATE STREAM
  // =========================================================

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // =========================================================
  // SIGNUP WITH EMAIL
  // =========================================================

  Future<Map<String, dynamic>> signUpWithEmail({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      print("🔄 Creating account: $email");

      final methods =
      await _auth.fetchSignInMethodsForEmail(email.trim());

      if (methods.isNotEmpty) {
        return {
          'success': false,
          'errorCode': 'email-already-in-use',
          'message': 'This email is already registered.',
        };
      }

      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final User user = userCredential.user!;

      await user.updateDisplayName(fullName);

      await user.reload();

      final refreshedUser = _auth.currentUser!;

      await _firestore.collection('users').doc(refreshedUser.uid).set({
        'uid': refreshedUser.uid,
        'email': refreshedUser.email,
        'fullName': fullName,
        'displayName': fullName,
        'photoURL': '',
        'photoUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
        'authProvider': 'email',
        'signInMethod': 'email',
        'profileCompleted': false,
        'notifications': true,
        'plants': [],
        'joinDate':
        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      });

      print("✅ Signup completed");

      return {
        'success': true,
        'message': 'Account created successfully!',
        'user': refreshedUser,
        'uid': refreshedUser.uid,
      };
    } on FirebaseAuthException catch (e) {
      print("❌ Signup Error: ${e.code}");

      String errorMessage = 'Signup failed';

      switch (e.code) {
        case 'email-already-in-use':
          errorMessage = 'This email is already registered.';
          break;

        case 'invalid-email':
          errorMessage = 'Please enter a valid email.';
          break;

        case 'weak-password':
          errorMessage = 'Password should be at least 6 characters.';
          break;

        case 'network-request-failed':
          errorMessage = 'Check your internet connection.';
          break;

        default:
          errorMessage = e.message ?? 'Signup failed.';
      }

      return {
        'success': false,
        'errorCode': e.code,
        'message': errorMessage,
      };
    } catch (e) {
      print("❌ Signup Unexpected Error: $e");

      return {
        'success': false,
        'errorCode': 'unknown',
        'message': 'Something went wrong.',
      };
    }
  }

  // =========================================================
  // EMAIL LOGIN
  // =========================================================

  Future<Map<String, dynamic>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      print("🔄 Signing in: $email");

      UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await userCredential.user?.reload();

      final User? user = _auth.currentUser;

      if (user == null) {
        return {
          'success': false,
          'message': 'User session not found.',
        };
      }

      await _firestore.collection('users').doc(user.uid).set({
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final userDoc =
      await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        await _firestore.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'email': user.email ?? '',
          'fullName':
          user.displayName ??
              user.email?.split('@').first ??
              'Plant Lover',
          'displayName':
          user.displayName ??
              user.email?.split('@').first ??
              'Plant Lover',
          'photoURL': user.photoURL ?? '',
          'photoUrl': user.photoURL ?? '',
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'authProvider': 'email',
          'signInMethod': 'email',
        });
      }

      print("✅ Login success");

      return {
        'success': true,
        'message': 'Login successful!',
        'user': user,
        'uid': user.uid,
      };
    } on FirebaseAuthException catch (e) {
      print("❌ Login Error: ${e.code}");

      String errorMessage = 'Login failed';

      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'No account found with this email.';
          break;

        case 'wrong-password':
          errorMessage = 'Incorrect password.';
          break;

        case 'invalid-credential':
          errorMessage = 'Invalid email or password.';
          break;

        case 'network-request-failed':
          errorMessage = 'Check your internet connection.';
          break;

        case 'too-many-requests':
          errorMessage = 'Too many attempts. Try again later.';
          break;

        default:
          errorMessage = e.message ?? 'Login failed.';
      }

      return {
        'success': false,
        'errorCode': e.code,
        'message': errorMessage,
      };
    } catch (e) {
      print("❌ Login Unexpected Error: $e");

      return {
        'success': false,
        'errorCode': 'unknown',
        'message': 'Something went wrong.',
      };
    }
  }

  // =========================================================
  // GOOGLE SIGN IN
  // =========================================================

  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      print("🔄 Google Sign-In starting...");


      await _googleSignIn.signOut();

      await _auth.signOut();

      await Future.delayed(const Duration(milliseconds: 300));

      final GoogleSignInAccount? googleUser =
      await _googleSignIn.signIn();

      if (googleUser == null) {
        return {
          'success': false,
          'errorCode': 'cancelled',
          'message': 'Sign in cancelled.',
        };
      }

      final GoogleSignInAuthentication googleAuth =
      await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential userCredential =
      await _auth.signInWithCredential(credential);

      await userCredential.user?.reload();

      final User? user = _auth.currentUser;

      if (user == null) {
        return {
          'success': false,
          'message': 'Google authentication failed.',
        };
      }

      await saveGoogleUserToFirestore(user, googleUser);

      await Future.delayed(const Duration(milliseconds: 500));

      print("✅ Google login completed");

      return {
        'success': true,
        'message': 'Google login successful!',
        'user': user,
        'uid': user.uid,
      };
    } on FirebaseAuthException catch (e) {
      print("❌ Google Firebase Error: ${e.code}");

      String errorMessage = 'Google sign in failed';

      switch (e.code) {
        case 'account-exists-with-different-credential':
          errorMessage =
          'Account exists with different sign in method.';
          break;

        case 'network-request-failed':
          errorMessage = 'Check your internet connection.';
          break;

        case 'invalid-credential':
          errorMessage = 'Invalid Google credentials.';
          break;

        default:
          errorMessage = e.message ?? 'Google sign in failed.';
      }

      return {
        'success': false,
        'errorCode': e.code,
        'message': errorMessage,
      };
    } catch (e) {
      print("❌ Google Unexpected Error: $e");

      return {
        'success': false,
        'errorCode': 'unknown',
        'message': 'Google sign in failed.',
      };
    }
  }

  // =========================================================
  //  SAVE GOOGLE USER
  // =========================================================

  Future<void> saveGoogleUserToFirestore(
      User? user,
      GoogleSignInAccount googleUser,
      ) async {
    if (user == null) return;

    try {
      final userRef = _firestore.collection('users').doc(user.uid);

      await userRef.set({
        'uid': user.uid,
        'fullName':
        user.displayName ??
            googleUser.displayName ??
            'Google User',
        'displayName':
        user.displayName ??
            googleUser.displayName ??
            'Google User',
        'name':
        user.displayName ??
            googleUser.displayName ??
            'Google User',
        'email': user.email ?? googleUser.email,
        'photoURL': user.photoURL ?? googleUser.photoUrl ?? '',
        'photoUrl': user.photoURL ?? googleUser.photoUrl ?? '',
        'updatedAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
        'authProvider': 'google',
        'signInMethod': 'google',
        'notifications': true,
        'profileCompleted': true,
        'joinDate':
        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      }, SetOptions(merge: true));

      print("✅ Google user saved");
    } catch (e) {
      print("❌ Save Google User Error: $e");
    }
  }

  // =========================================================
  // GET USER DATA
  // =========================================================

  Future<Map<String, dynamic>?> getUserData(String userId) async {
    try {
      final doc =
      await _firestore.collection('users').doc(userId).get();

      if (!doc.exists) return null;

      return doc.data();
    } catch (e) {
      print("❌ getUserData Error: $e");
      return null;
    }
  }

  // =========================================================
  // UPDATE USER DATA
  // =========================================================

  Future<void> updateUserData(
      String userId,
      Map<String, dynamic> data,
      ) async {
    try {
      await _firestore.collection('users').doc(userId).set(
        {
          ...data,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      print("✅ User data updated");
    } catch (e) {
      print("❌ Update user error: $e");
    }
  }

  // =========================================================
  // GET CURRENT USER
  // =========================================================

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // =========================================================
  // SIGN OUT FIXED
  // =========================================================

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _googleSignIn.disconnect().catchError((_) {});

      await _auth.signOut();

      print("✅ Fully signed out");
    } catch (e) {
      print("❌ SignOut Error: $e");
    }
  }

  // =========================================================
  // SAVE DIAGNOSIS
  // =========================================================

  Future<void> saveDiagnosis(PlantDiagnosis diagnosis) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User not logged in');
    }

    await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('diagnoses')
        .add(diagnosis.toMap());
  }

  // =========================================================
  // PROFILE IMAGE UPLOAD
  // =========================================================

  Future<String> uploadProfileImage(
      String userId,
      File imageFile,
      ) async {
    try {
      Reference ref = FirebaseStorage.instance
          .ref()
          .child('profile_images')
          .child('$userId.jpg');

      UploadTask uploadTask = ref.putFile(imageFile);

      TaskSnapshot snapshot = await uploadTask;

      String downloadUrl =
      await snapshot.ref.getDownloadURL();

      await _firestore.collection('users').doc(userId).set({
        'photoURL': downloadUrl,
        'photoUrl': downloadUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      await _auth.currentUser?.updatePhotoURL(downloadUrl);

      await _auth.currentUser?.reload();

      print("✅ Profile image updated");

      return downloadUrl;
    } catch (e) {
      print("❌ Upload image error: $e");
      throw Exception("Failed to upload image");
    }
  }

  // =========================================================
  // RESET PASSWORD
  // =========================================================

  Future<Map<String, dynamic>> sendPasswordResetEmail(
      String email,
      ) async {
    try {
      await _auth.sendPasswordResetEmail(
        email: email.trim(),
      );

      return {
        'success': true,
        'message': 'Password reset email sent.',
      };
    } on FirebaseAuthException catch (e) {
      return {
        'success': false,
        'errorCode': e.code,
        'message': e.message ?? 'Reset failed',
      };
    } catch (e) {
      return {
        'success': false,
        'errorCode': 'unknown',
        'message': 'Something went wrong',
      };
    }
  }
}