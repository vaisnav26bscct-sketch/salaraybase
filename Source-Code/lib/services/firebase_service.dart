import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import '../models/achievement.dart';
import '../models/negotiation_outcome.dart';
import '../models/salary_entry.dart';

/// Handles Firebase initialization and Firestore operations gracefully.
/// If real Firebase credentials have not been configured yet, the app
/// continues running in local preview mode instead of crashing.
class FirebaseService {
  FirebaseService._();

  static final FirebaseService instance = FirebaseService._();

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    try {
      final options = DefaultFirebaseOptions.currentPlatform;
      if (options.apiKey.startsWith('YOUR_') || options.apiKey.isEmpty) {
        _isInitialized = false;
        debugPrint(
          'Firebase placeholder config detected; running in local mode.',
        );
        return;
      }
      await Firebase.initializeApp(options: options);
      _isInitialized = true;
    } catch (error) {
      _isInitialized = false;
      debugPrint('Firebase init skipped (configure via flutterfire): $error');
    }
  }

  User? get currentUser =>
      _isInitialized ? FirebaseAuth.instance.currentUser : null;

  /// Creates a Firebase Auth account and stores the user profile in Firestore.
  /// When Firebase is not configured with a real API key, succeeds in local
  /// mode so users can test the app without encountering API key errors.
  Future<UserCredential?> registerWithEmailAndPassword({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    if (!_isInitialized) {
      return null;
    }

    final credential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      await user.updateDisplayName(name.trim());
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name.trim(),
        'email': email.trim(),
        'phone': phone.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    return credential;
  }

  /// Signs in an existing user with Firebase Authentication.
  /// When Firebase is not configured with a real API key, succeeds in local
  /// mode so users can explore the app without API key errors.
  Future<UserCredential?> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (!_isInitialized) {
      return null;
    }

    return FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Signs out the current user if Firebase is initialized.
  Future<void> signOut() async {
    if (!_isInitialized) return;
    await FirebaseAuth.instance.signOut();
  }

  CollectionReference<Map<String, dynamic>>? get _entriesCollection {
    if (!_isInitialized) return null;
    final uid = currentUser?.uid ?? 'local_demo';
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('salary_entries');
  }

  /// Saves a new salary entry or updates an existing one in Cloud Firestore.
  Future<void> saveOrUpdateSalaryEntry(SalaryEntry entry) async {
    final collection = _entriesCollection;
    if (collection == null) return;
    await collection
        .doc(entry.id)
        .set(entry.toMap(), SetOptions(merge: true));
  }

  /// Alias kept for convenience when updating an existing salary record.
  Future<void> updateSalaryEntry(SalaryEntry entry) =>
      saveOrUpdateSalaryEntry(entry);

  Stream<List<SalaryEntry>> watchSalaryEntries() {
    final collection = _entriesCollection;
    if (collection == null) {
      return const Stream.empty();
    }
    return collection
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SalaryEntry.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  CollectionReference<Map<String, dynamic>>? get _achievementsCollection {
    if (!_isInitialized) return null;
    final uid = currentUser?.uid ?? 'local_demo';
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('achievements');
  }

  /// Adds or updates an achievement record in Cloud Firestore.
  Future<void> saveOrUpdateAchievement(Achievement achievement) async {
    final collection = _achievementsCollection;
    if (collection == null) return;
    await collection
        .doc(achievement.id)
        .set(achievement.toMap(), SetOptions(merge: true));
  }

  /// Deletes an achievement record from Cloud Firestore.
  Future<void> deleteAchievement(String id) async {
    final collection = _achievementsCollection;
    if (collection == null) return;
    await collection.doc(id).delete();
  }

  Stream<List<Achievement>> watchAchievements() {
    final collection = _achievementsCollection;
    if (collection == null) {
      return const Stream.empty();
    }
    return collection
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => Achievement.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  CollectionReference<Map<String, dynamic>>? get _outcomesCollection {
    if (!_isInitialized) return null;
    final uid = currentUser?.uid ?? 'local_demo';
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('negotiation_outcomes');
  }

  /// Saves or updates a negotiation outcome record in Cloud Firestore.
  Future<void> saveNegotiationOutcome(NegotiationOutcome outcome) async {
    final collection = _outcomesCollection;
    if (collection == null) return;
    await collection
        .doc(outcome.id)
        .set(outcome.toMap(), SetOptions(merge: true));
  }

  /// Deletes a negotiation outcome record from Cloud Firestore.
  Future<void> deleteNegotiationOutcome(String id) async {
    final collection = _outcomesCollection;
    if (collection == null) return;
    await collection.doc(id).delete();
  }

  Stream<List<NegotiationOutcome>> watchNegotiationOutcomes() {
    final collection = _outcomesCollection;
    if (collection == null) {
      return const Stream.empty();
    }
    return collection
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => NegotiationOutcome.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
