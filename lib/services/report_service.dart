import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/waste_report.dart';
import 'gamification_service.dart';

class ReportService {
  final CollectionReference _reportsCollection =
      FirebaseFirestore.instance.collection('reports');

  // Add Report
  Future<void> addReport(WasteReport report) async {
    try {
      // Use the report's ID as the document ID
      await _reportsCollection.doc(report.id).set(report.toMap());
    } catch (e) {
      throw Exception('Failed to add report: $e');
    }
  }

  // Get All Reports (Stream)
  Stream<List<WasteReport>> getReports() {
    return _reportsCollection
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        
        return WasteReport.fromMap(data);
      }).toList();
    });
  }

  // Update Report Status
  Future<void> updateReportStatus(String id, String status) async {
    try {
      await _reportsCollection.doc(id).update({
        'status': status,
        'municipalityResponseAt': DateTime.now()
            .toIso8601String(), // Optional: only update if resolved/approved?
      });

      if (status == 'approved') {
        DocumentSnapshot doc = await _reportsCollection.doc(id).get();
        if (doc.exists) {
          final data = doc.data() as Map<String, dynamic>;
          final reporterId = data['reporterId'];
          if (reporterId != null && reporterId != 'guest') {
            await GamificationService().earnPoints(userId: reporterId, points: 10, reason: 'Report approved');
          }
        }
      }
    } catch (e) {
      throw Exception('Failed to update report status: $e');
    }
  }

  // Get User Reports
  Stream<List<WasteReport>> getUserReports(String userId) {
    return _reportsCollection
        .where('reporterId', isEqualTo: userId)
        .orderBy('submittedAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => WasteReport.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }
}
