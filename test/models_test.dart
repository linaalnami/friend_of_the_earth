import 'package:flutter_test/flutter_test.dart';
import 'package:friend_of_the_earth/models/user.dart';
import 'package:friend_of_the_earth/models/waste_report.dart';

void main() {
  group('User Model Tests', () {
    test('User toJson and fromJson', () {
      final user = User(
        id: '123',
        name: 'Test User',
        email: 'test@example.com',
        location: 'Test City',
        joinedAt: DateTime(2023, 1, 1),
      );

      final json = user.toJson();
      final fromJson = User.fromJson(json);

      expect(fromJson.id, user.id);
      expect(fromJson.name, user.name);
      expect(fromJson.email, user.email);
      expect(fromJson.points, user.points);
      expect(fromJson.role, 'user'); // Default role
    });

    test('User admin role', () {
      final admin = User(
        id: 'admin',
        name: 'Admin',
        email: 'admin@test.com',
        location: 'City',
        role: 'admin',
        joinedAt: DateTime.now(),
      );
      expect(admin.role, 'admin');
      expect(User.fromJson(admin.toJson()).role, 'admin');
    });

    test('User points operations', () {
      final user = User(
        id: '123',
        name: 'Test',
        email: 'test@test.com',
        location: 'City',
        joinedAt: DateTime.now(),
      );

      user.addPoints(100);
      expect(user.points, 100);

      user.redeemPoints(50);
      expect(user.points, 50);

      user.redeemPoints(100); // Should not go negative
      expect(user.points, 50);
    });
  });

  group('WasteReport Model Tests', () {
    test('WasteReport toJson and fromJson', () {
      final report = WasteReport(
        id: 'r1',
        reporterId: 'u1',
        imagePath: 'path/to/img',
        latitude: 10.0,
        longitude: 20.0,
        status: 'pending',
        ticketNumber: 'T-123',
        submittedAt: DateTime(2023, 1, 1),
      );

      final json = report.toMap();
      final fromJson = WasteReport.fromMap(json);

      expect(fromJson.id, report.id);
      expect(fromJson.ticketNumber, report.ticketNumber);
      expect(fromJson.status, 'pending');
    });

    test('WasteReport status updates', () {
      final report = WasteReport(
        id: 'r1',
        reporterId: 'u1',
        imagePath: 'path',
        latitude: 0,
        longitude: 0,
        status: 'pending',
        ticketNumber: 'T-1',
        submittedAt: DateTime.now(),
      );

      report.markApproved();
      expect(report.status, 'approved');
      expect(report.municipalityResponseAt, isNotNull);

      report.markResolved();
      expect(report.status, 'resolved');
    });
  });
}
