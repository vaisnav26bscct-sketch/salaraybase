import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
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
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
    } catch (error) {
      _isInitialized = false;
      debugPrint('Firebase init skipped (configure via flutterfire): $error');
    }
  }

  User? get currentUser =>
      _isInitialized ? FirebaseAuth.instance.currentUser : null;

  CollectionReference<Map<String, dynamic>>? get _entriesCollection {
    if (!_isInitialized) return null;
    final uid = currentUser?.uid ?? 'local_demo';
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('salary_entries');
  }

  Future<void> addSalaryEntry(SalaryEntry entry) async {
    final collection = _entriesCollection;
    if (collection == null) return;
    await collection.doc(entry.id).set(entry.toMap());
  }

  Stream<List<SalaryEntry>> watchSalaryEntries() {
    final collection = _entriesCollection;
    if (collection == null) {
      return const Stream.empty();
    }
    return collection
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SalaryEntry.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }
}
