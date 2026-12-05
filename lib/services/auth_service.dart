import '../models/user_model.dart';
import 'supabase_config.dart';

class AuthService {
  Future<UserModel?> login(String username, String password) async {
    var data = await SupabaseConfig.getClient()
        .from('users')
        .select()
        .eq('username', username)
        .eq('password', password)
        .maybeSingle();

    if (data == null) {
      return null;
    }

    return UserModel.fromMap(data);
  }
}
