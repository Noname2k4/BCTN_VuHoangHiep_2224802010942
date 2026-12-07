import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

class UserManagerViewModel extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _requireAdmin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) throw Exception('Please sign in.');
    final profile = await _firestore.collection('users').doc(uid).get();
    if (profile.data()?['role'] != 'admin' ||
        profile.data()?['isActive'] != true) {
      throw Exception('Only active admins can manage users.');
    }
  }

  // Fetch all users from Firestore
  Future<List<UserModel>> fetchAllUsers() async {
    await _requireAdmin();
    final snapshot = await _firestore.collection("users").get();

    return snapshot.docs
        .map((d) => UserModel.fromMap(d.data()))
        .toList();
  }

  // Delete user by UID
  Future<void> deleteUser(String uid) async {
    await _requireAdmin();
    final callerUid = FirebaseAuth.instance.currentUser!.uid;
    if (uid == callerUid) {
      throw Exception('Cannot delete your own admin profile.');
    }
    final target = _firestore.collection('users').doc(uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(target);
      if (snapshot.data()?['role']?.toString().toLowerCase() == 'admin') {
        throw Exception('Cannot delete an admin profile.');
      }
      transaction.delete(target);
    });
  }

  // update status user
  Future<void> updateUserStatus(String uid, bool isActive) async {
    await _requireAdmin();
    await _firestore.collection('users').doc(uid).update({
      'isActive': isActive,
    });
  }
}
