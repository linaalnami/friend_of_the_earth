import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:friend_of_the_earth/firebase_options.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'services/auth_service.dart';
import 'services/user_service.dart';
import 'services/report_service.dart';
import 'services/location_service.dart';
import 'services/gamification_service.dart';
import 'services/supabase_storage_service.dart';
import 'services/ai_service.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
  }

  // Initialize Supabase
  // TODO: Replace with your actual Supabase URL and anon key
  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://tqscpbtdkdbsxbalhzyn.supabase.co',
    ),
    anonKey: const String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InRxc2NwYnRka2Ric3hiYWxoenluIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIyMTE5MDQsImV4cCI6MjA4Nzc4NzkwNH0.cMAkOh7DmYkCLv_1WhHOcXOehP3uqc_TFwwMKE2ckgU',
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        Provider<UserService>(create: (_) => UserService()),
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<ReportService>(create: (_) => ReportService()),
        Provider<LocationService>(create: (_) => LocationService()),
        Provider<GamificationService>(create: (_) => GamificationService()),
        Provider<SupabaseStorageService>(
            create: (_) => SupabaseStorageService()),
        Provider<AIService>(create: (_) => AIService()),
      ],
      child: const FriendOfTheEarthApp(),
    ),
  );
}
