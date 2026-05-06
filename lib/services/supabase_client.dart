//lib/services/supabase_client.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const url = 'https://bqmyocflmrtqzjkbomei.supabase.co'; 
  static const anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJxbXlvY2ZsbXJ0cXpqa2JvbWVpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU4Mjg1OTMsImV4cCI6MjA5MTQwNDU5M30.6l96WgfIyFG8mfca-GZuoolluh9vdUoKhf1j1QtWeis';

  static SupabaseClient get client => Supabase.instance.client;
}
//handles backend config.