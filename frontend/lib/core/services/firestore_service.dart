import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../models/app_user.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersCollection =>
      _firestore.collection('users');

  Future<void> createUser(AppUser user) async {
    try {
      debugPrint("Creating Firestore document for uid: ${user.uid} in users collection");
      await _usersCollection.doc(user.uid).set(user.toMap());
      debugPrint("Firestore Document Created successfully for uid: ${user.uid}");
    } catch (e, stack) {
      debugPrint("Error creating Firestore document for uid ${user.uid}: $e\n$stack");
      rethrow;
    }
  }

  Future<AppUser?> getUser(String uid) async {
    try {
      debugPrint("Fetching Firestore document for uid: $uid");
      final doc = await _usersCollection.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        debugPrint("Firestore document found for uid: $uid");
        return AppUser.fromMap(doc.data()!);
      }
      debugPrint("No Firestore document found for uid: $uid");
      return null;
    } catch (e, stack) {
      debugPrint("Error fetching Firestore document for uid $uid: $e\n$stack");
      rethrow;
    }
  }

  Future<void> updateUser(AppUser user) async {
    try {
      debugPrint("Updating Firestore document for uid: ${user.uid}");
      await _usersCollection.doc(user.uid).update(user.toMap());
      debugPrint("Firestore document updated for uid: ${user.uid}");
    } catch (e, stack) {
      debugPrint("Error updating Firestore document for uid ${user.uid}: $e\n$stack");
      rethrow;
    }
  }

  Future<void> deleteUser(String uid) async {
    try {
      debugPrint("Deleting Firestore document for uid: $uid");
      await _usersCollection.doc(uid).delete();
      debugPrint("Firestore document deleted for uid: $uid");
    } catch (e, stack) {
      debugPrint("Error deleting Firestore document for uid $uid: $e\n$stack");
      rethrow;
    }
  }
}
