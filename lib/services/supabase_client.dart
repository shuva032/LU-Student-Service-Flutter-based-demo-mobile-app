//lib/services/supabase_client.dart

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const url = 'https://bqmyocflmrtqzjkbomei.supabase.co'; 
  static const anonKey = 'sb_publishable_6ij32oIVw9m-abnSrXXByA_GHkLdASD';

  static SupabaseClient get client => Supabase.instance.client;
}
//handles backend config.