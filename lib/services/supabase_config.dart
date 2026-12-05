import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static String url = 'https://dfpbhpnkktiqmekmmroa.supabase.co';
  static String anonKey = 'sb_publishable_PvtGv46iuuf1haM-yZz8MA_ZDTdoLlX';

  static Future<void> init() async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
  }

  static SupabaseClient getClient() {
    return Supabase.instance.client;
  }
}
