import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/badge_reward.dart';
import '../models/points_transaction.dart';
import 'user_service.dart';

class GamificationService {
  final CollectionReference _badgesCollection =
      FirebaseFirestore.instance.collection('badges');
  final CollectionReference _transactionsCollection =
      FirebaseFirestore.instance.collection('transactions');

  final UserService _userService = UserService();

  // Get All Badges
  Stream<List<BadgeReward>> getBadges() {
    return _badgesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return BadgeReward.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // Add Badge (Admin)
  Future<void> addBadge(BadgeReward badge) async {
    try {
      await _badgesCollection.doc(badge.id).set(badge.toMap());
    } catch (e) {
      throw Exception('Failed to add badge: $e');
    }
  }

  // Earn Points
  Future<void> earnPoints(
      {required String userId,
      required int points,
      required String reason}) async {
    try {
      // 1. Update User Points
      await _userService.addPoints(userId, points);

      // 2. Create Transaction Record
      final transaction = PointsTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        type: 'earn',
        points: points,
        timestamp: DateTime.now(),
        reason: reason,
      );

      await _transactionsCollection
          .doc(transaction.id)
          .set(transaction.toMap());
    } catch (e) {
      throw Exception('Failed to process earned points: $e');
    }
  }

  // Redeem Points
  Future<void> redeemPoints(
      {required String userId,
      required int points,
      required String reason}) async {
    try {
      // 1. Deduct User Points (Passing negative value if addPoints just adds, or implement deductPoints)
      // Assuming addPoints handles positive integers, we might need a deduct method or pass negative.
      // Checking UserService: it uses FieldValue.increment(points). So passing negative works.
      await _userService.addPoints(userId, -points);

      // 2. Create Transaction Record
      final transaction = PointsTransaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        type: 'spend',
        points: points,
        timestamp: DateTime.now(),
        reason: reason,
      );

      await _transactionsCollection
          .doc(transaction.id)
          .set(transaction.toMap());
    } catch (e) {
      throw Exception('Failed to redeem points: $e');
    }
  }

  // Get User Transactions
  Stream<List<PointsTransaction>> getUserTransactions(String userId) {
    return _transactionsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              PointsTransaction.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}
