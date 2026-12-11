import 'app_database.dart';

/// A single shared [AppDatabase] instance for the whole app.
///
/// This is intentionally simple rather than routed through a DI
/// framework (Riverpod, get_it, etc.) — there's exactly one database
/// and one obvious lifetime (the whole app run), so a global is the
/// least ceremony that's still correct. If the app grows enough state
/// providers that passing this around by hand gets tedious, that's the
/// point to introduce Riverpod, not before.
final AppDatabase appDatabase = AppDatabase();
