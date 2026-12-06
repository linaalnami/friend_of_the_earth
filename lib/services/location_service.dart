import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/recycling_location.dart';

class LocationService {
  final CollectionReference _locationsCollection =
      FirebaseFirestore.instance.collection('locations');

  // Get All Locations (Stream)
  Stream<List<RecyclingLocation>> getLocations() {
    return _locationsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return RecyclingLocation.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  // Add Location
  Future<void> addLocation(RecyclingLocation location) async {
    try {
      await _locationsCollection.doc(location.id).set(location.toMap());
    } catch (e) {
      throw Exception('Failed to add location: $e');
    }
  }

  // Delete Location
  Future<void> deleteLocation(String id) async {
    try {
      await _locationsCollection.doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete location: $e');
    }
  }

  // Update Location
  Future<void> updateLocation(RecyclingLocation location) async {
    try {
      await _locationsCollection.doc(location.id).update(location.toMap());
    } catch (e) {
      throw Exception('Failed to update location: $e');
    }
  }
}
