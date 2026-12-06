import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class UserService {
  final CollectionReference _usersCollection =
      FirebaseFirestore.instance.collection('users');

  // Create User
  Future<void> createUser(User user) async {
    try {
      await _usersCollection.doc(user.id).set(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to create user: $e');
    }
  }

  // Get User
  Future<User?> getUser(String uid) async {
    try {
      DocumentSnapshot doc = await _usersCollection.doc(uid).get();
      if (doc.exists) {
        return User.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch user: $e');
    }
  }

  // Update User
  Future<void> updateUser(User user) async {
    try {
      await _usersCollection.doc(user.id).update(user.toFirestore());
    } catch (e) {
      throw Exception('Failed to update user: $e');
    }
  }

  // Get User Count
  Future<int> getUserCount() async {
    try {
      final countQuery = _usersCollection.count();
      final AggregateQuerySnapshot snapshot = await countQuery.get();
      return snapshot.count ?? 0;
    } catch (e) {
      throw Exception('Failed to get user count: $e');
    }
  }

  // Add Points
  Future<void> addPoints(String uid, int points) async {
    try {
      await _usersCollection.doc(uid).update({
        'points': FieldValue.increment(points),
      });
    } catch (e) {
      throw Exception('Failed to add points: $e');
    }
  }

  // Increment Reports Submitted
  Future<void> incrementReportsSubmitted(String uid) async {
    try {
      await _usersCollection.doc(uid).update({
        'reportsSubmitted': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment reports: $e');
    }
  }

  // Delete User (Admin only typically)
  Future<void> deleteUser(String uid) async {
    try {
      await _usersCollection.doc(uid).delete();
    } catch (e) {
      throw Exception('Failed to delete user: $e');
    }
  }

  // Get All Users (For Admin)
  Stream<List<User>> getUsers() {
    return _usersCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => User.fromFirestore(doc)).toList();
    });
  }

  // Toggle Block status
  Future<void> toggleBlockUser(String uid, bool block) async {
    try {
      await _usersCollection.doc(uid).update({'isBlocked': block});
    } catch (e) {
      throw Exception('Failed to update block status: $e');
    }
  }
}
