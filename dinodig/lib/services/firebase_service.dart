import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Handles Firebase initialization, authentication, and Cloud Firestore
/// persistence for user info, quiz scores, collected fossils, and badges.
/// Falls back gracefully to local in-memory mode if Firebase config files
/// (google-services.json / GoogleService-Info.plist) are not yet added.
class FirebaseService {
  bool _initialized = false;

  bool get isAvailable => _initialized;

  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  String? get currentUid =>
      _initialized ? FirebaseAuth.instance.currentUser?.uid : null;

  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
  }) async {
    if (!_initialized) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveProgress({
    required String uid,
    required int stars,
    required int tilesExcavated,
    required int bestQuizScore,
    required int quizzesCompleted,
    required List<String> discoveredIds,
    required List<String> unlockedBadges,
  }) async {
    if (!_initialized) return;
    await FirebaseFirestore.instance.collection('users').doc(uid).set({
      'stars': stars,
      'tilesExcavated': tilesExcavated,
      'bestQuizScore': bestQuizScore,
      'quizzesCompleted': quizzesCompleted,
      'discoveredIds': discoveredIds,
      'unlockedBadges': unlockedBadges,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, dynamic>?> loadProgress(String uid) async {
    if (!_initialized) return null;
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    return doc.data();
  }
}
