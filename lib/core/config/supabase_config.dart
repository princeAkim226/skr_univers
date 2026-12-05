/// Supabase self-hosté sur le VPS (Coolify), schéma isolé `bplace`.
/// L'API publique est https://api.raaga-bf.com — les anciens projets cloud sont hors ligne.
class SupabaseConfig {
  static const String supabaseUrl = 'https://api.raaga-bf.com';
  static const String supabaseAnonKey = 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJzdXBhYmFzZSIsImlhdCI6MTc4OTM3OTc2MCwiZXhwIjo0OTQ1MDUzMzYwLCJyb2xlIjoiYW5vbiJ9.qFdsqIcMeQeGUYJaV5TjGvYZq84qg3L16p_uFS0qeZk';

  /// Schéma Postgres dédié. `public` et `sooma` ne sont pas utilisés par B-Place.
  static const String dbSchema = 'bplace';
}
