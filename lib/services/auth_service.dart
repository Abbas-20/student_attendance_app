import '../core/security/password_helper.dart';
import '../models/user_model.dart';
import 'supabase_config.dart';

class AuthService {
  Future<UserModel?> login(String username, String password) async {
    String hashedPassword = PasswordHelper.hashPassword(password);

    var data = await SupabaseConfig.getClient()
        .from('users')
        .select()
        .eq('username', username)
        .eq('password', hashedPassword)
        .maybeSingle();

    if (data == null) {
      return null;
    }

    return UserModel.fromMap(data);
  }
}
