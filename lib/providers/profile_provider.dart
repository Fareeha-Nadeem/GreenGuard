import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';

class ProfileProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  User? _currentUser;
  File? _profileImage;
  String? _profileImageUrl;
  Map<String, dynamic>? _userData;

  bool _disposed = false;
  bool _isLoading = true;
  String _joinDate = '';
  int _plantCount = 0;

  StreamSubscription<QuerySnapshot>? _plantsSubscription;

  User? get currentUser => _currentUser;
  Map<String, dynamic>? get userData => _userData;
  File? get profileImage => _profileImage;
  String? get profileImageUrl => _profileImageUrl;
  bool get isLoading => _isLoading;
  String get joinDate => _joinDate;
  int get plantCount => _plantCount;

  ProfileProvider() {
    Future.microtask(() async {
      await _initialize();
    });
  }

  Future<void> _initialize() async {
    _currentUser = FirebaseAuth.instance.currentUser;

    if (_currentUser == null) {
      print('❌ No user logged in during init');
      _isLoading = false;
      notifyListeners();
      return;
    }

    print('🔄 ProfileProvider init: Loading data for ${_currentUser!.uid}');

    try {
      await _loadLocalImage();
      await _loadUserData();
    } catch (e) {
      print('❌ ProfileProvider init error: $e');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _saveLocalImage(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_image_path', path);
    print('✅ Local image saved: $path');
  }

  Future<void> _loadLocalImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path');

    if (path != null && File(path).existsSync()) {
      _profileImage = File(path);
      print('✅ Local image loaded: $path');
    }
  }

  Future<void> _loadUserData() async {
    if (_currentUser == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      print('🔄 Loading user data from Firestore...');

      _userData = await _firebaseService.getUserData(_currentUser!.uid);

      if (_userData == null || _userData!.isEmpty) {
        print('⚠️ No user data in Firestore, creating basic data');
        _userData = {
          'fullName': _currentUser!.displayName ?? 'Plant Lover',
          'email': _currentUser!.email ?? '',
          'photoUrl': _currentUser!.photoURL ?? '',
          'photoURL': _currentUser!.photoURL ?? '',
        };
        await _firebaseService.updateUserData(_currentUser!.uid, _userData!);
      }

      print('✅ User data loaded:');
      print('   Name: ${_userData?['fullName']}');
      print('   Email: ${_userData?['email']}');
      print('   photoUrl: ${_userData?['photoUrl']}');
      print('   photoURL: ${_userData?['photoURL']}');

      _joinDate = _userData?['joinDate'] ?? await _generateJoinDate();


      _profileImageUrl = _userData?['photoUrl'] ??
          _userData?['photoURL'] ??
          _currentUser?.photoURL;

      print('✅ Final profileImageUrl: $_profileImageUrl');

      await _fetchPlantCount();
      _startListeningToPlants();

    } catch (e) {
      print('❌ Error loading user data: $e');
    } finally {
      _isLoading = false;
      print('✅ _loadUserData complete - notifying listeners');
      notifyListeners();
    }
  }

  Future<String> _generateJoinDate() async {
    final now = DateTime.now();
    final date = '${now.day}/${now.month}/${now.year}';

    if (_currentUser != null) {
      await _firebaseService.updateUserData(_currentUser!.uid, {
        'joinDate': date,
      }).catchError((e) {
        print('⚠️ Error saving join date: $e');
      });
    }

    return date;
  }

  Future<void> _fetchPlantCount() async {
    if (_currentUser == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('diagnoses')
          .get();

      _plantCount = snapshot.docs.length;
      print('✅ Plant count fetched: $_plantCount');
    } catch (e) {
      print('❌ Error fetching plant count: $e');
      _plantCount = 0;
    }
  }

  Future<void> fetchPlantCount() async {
    if (_currentUser == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .collection('diagnoses')
          .get();

      _plantCount = snapshot.docs.length;
      print('✅ Plant count fetched: $_plantCount');
      notifyListeners();
    } catch (e) {
      print('❌ Error fetching plant count: $e');
    }
  }

  // ===========================
//  _startListeningToPlants()
// ===========================

  Future<void> _startListeningToPlants() async {
    if (_currentUser == null) return;

    await _plantsSubscription?.cancel();

    _plantsSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(_currentUser!.uid)
        .collection('diagnoses')
        .snapshots()
        .listen((snapshot) {
      _plantCount = snapshot.docs.length;

      if (!_disposed) {
        notifyListeners();
      }
    }, onError: (e) {
      print('❌ Error listening to plants: $e');
    });
  }

  void startListeningToPlants() {
    _startListeningToPlants();
  }

  void stopListeningToPlants() {
    _plantsSubscription?.cancel();
    _plantsSubscription = null;
  }

  Future<void> updateProfileName(String name) async {
    if (_currentUser == null) return;

    _userData ??= {};
    _userData!['fullName'] = name;
    notifyListeners();

    await _firebaseService.updateUserData(_currentUser!.uid, {
      'fullName': name,
    });

    await refreshUserData();
  }

  // Update profile image
  Future<void> updateProfileImage(File image) async {
    if (_currentUser == null) return;

    // Show immediate UI update
    _profileImage = image;
    notifyListeners();

    // Save locally
    await _saveLocalImage(image.path);

    // Upload to Firebase Storage
    final url = await _firebaseService.uploadProfileImage(
      _currentUser!.uid,
      image,
    );

    print('✅ Uploaded image URL: $url');

    // Update local variables
    _profileImageUrl = url;
    if (_userData != null) {
      _userData!['photoUrl'] = url;
      _userData!['photoURL'] = url;
    }
    notifyListeners();

    // Update Firestore and Auth
    await _firebaseService.updateUserData(_currentUser!.uid, {
      'photoUrl': url,
      'photoURL': url,
    });

    await _currentUser!.updatePhotoURL(url);

    print('✅ Profile image updated successfully');
  }

  Future<void> refreshUserData() async {
    if (_currentUser == null) return;

    print('🔄 Refreshing user data...');

    try {
      final freshData = await _firebaseService.getUserData(_currentUser!.uid);

      if (freshData != null) {
        _userData = freshData;
        _profileImageUrl = _userData?['photoUrl'] ??
            _userData?['photoURL'] ??
            _currentUser?.photoURL;
        _joinDate = _userData?['joinDate'] ?? _joinDate;
      }

      await fetchPlantCount();

      print('✅ User data refreshed');
      print('   New profileImageUrl: $_profileImageUrl');

    } catch (e) {
      print('❌ Error refreshing user data: $e');
    }
  }

  Future<void> forceReload() async {
    try {
      print('🔄 FORCE RELOAD triggered');

      _isLoading = true;

      if (!_disposed) {
        notifyListeners();
      }

      _currentUser = FirebaseAuth.instance.currentUser;

      if (_currentUser == null) {
        print('❌ No current user');

        _isLoading = false;

        if (!_disposed) {
          notifyListeners();
        }

        return;
      }

      await _loadLocalImage();

      final freshData =
      await _firebaseService.getUserData(_currentUser!.uid);

      if (freshData != null) {
        _userData = freshData;

        _profileImageUrl =
            freshData['photoUrl'] ??
                freshData['photoURL'] ??
                _currentUser?.photoURL;

        _joinDate =
            freshData['joinDate'] ?? await _generateJoinDate();
      }

      await _fetchPlantCount();

      await _startListeningToPlants();

      print('✅ FORCE RELOAD COMPLETE');

    } catch (e) {
      print('❌ FORCE RELOAD ERROR: $e');
    } finally {
      _isLoading = false;

      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  // Get user name
  String getUserName() {
    final name = _userData?['fullName'] ??
        _userData?['displayName'] ??
        _currentUser?.displayName ??
        _currentUser?.email?.split('@').first ??
        'Plant Lover';
    print('📛 getUserName: $name');
    return name;
  }

  String getUserEmail() {
    final email = _userData?['email'] ?? _currentUser?.email ?? '';
    print('📧 getUserEmail: $email');
    return email;
  }

  // Get profile image with proper priority
  ImageProvider? getProfileImageProvider() {
    print('🔍 Getting profile image provider...');
    print('   _profileImage: ${_profileImage != null}');
    print('   _profileImageUrl: $_profileImageUrl');
    print('   _userData[photoUrl]: ${_userData?['photoUrl']}');
    print('   _currentUser.photoURL: ${_currentUser?.photoURL}');

    // Priority 1: Locally selected image (not yet uploaded)
    if (_profileImage != null) {
      print('✅ Using local file image');
      return FileImage(_profileImage!);
    }

    // Priority 2: Profile image URL from provider
    if (_profileImageUrl != null && _profileImageUrl!.isNotEmpty) {
      print('✅ Using profileImageUrl: $_profileImageUrl');
      return NetworkImage(_profileImageUrl!);
    }

    // Priority 3: PhotoUrl from userData
    if (_userData?['photoUrl'] != null && _userData!['photoUrl'].isNotEmpty) {
      print('✅ Using userData[photoUrl]: ${_userData!['photoUrl']}');
      return NetworkImage(_userData!['photoUrl']);
    }

    // Priority 4: PhotoURL from userData
    if (_userData?['photoURL'] != null && _userData!['photoURL'].isNotEmpty) {
      print('✅ Using userData[photoURL]: ${_userData!['photoURL']}');
      return NetworkImage(_userData!['photoURL']);
    }

    // Priority 5: Current user photoURL
    if (_currentUser?.photoURL != null && _currentUser!.photoURL!.isNotEmpty) {
      print('✅ Using currentUser.photoURL: ${_currentUser!.photoURL}');
      return NetworkImage(_currentUser!.photoURL!);
    }

    print('❌ No profile image found, using default');
    return null;
  }

  Future<void> clearUserData() async {
    print('🗑️ Clearing user data...');

    stopListeningToPlants();

    _currentUser = null;
    _profileImage = null;
    _profileImageUrl = null;
    _userData = null;
    _plantCount = 0;
    _joinDate = '';
    _isLoading = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('profile_image_path');

    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    stopListeningToPlants();
    super.dispose();
  }
}