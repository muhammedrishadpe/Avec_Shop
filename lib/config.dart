/// Where the app keeps its data.
///
/// Pass your Firebase Realtime Database URL at build time to use it.
/// Copy env.example.json to env.json (env.json is git-ignored), put your URL
/// in it and run:
///
///   flutter run --dart-define-from-file=env.json
///
/// Without it the app runs in demo mode: it starts with a few sample
/// products and keeps every change in memory until the app closes.
const String _firebaseDbUrl = String.fromEnvironment('FIREBASE_DB_URL');

String? get backendUrl {
  final url = _firebaseDbUrl.trim();
  if (url.isEmpty) return null;
  return url.endsWith('/') ? url.substring(0, url.length - 1) : url;
}
