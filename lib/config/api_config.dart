class ApiConfig {
  // Use 10.0.2.2 for Android emulator, or your machine's LAN IP for real devices
  static const String aiServerBaseUrl = 'http://192.168.1.6:5000';
  static const String classifyEndpoint = '/predict';
  static const Duration aiTimeout = Duration(seconds: 45);
}
