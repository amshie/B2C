import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../common/services/api_client.dart';
import '../../../common/services/token_store.dart';

final tokenStoreProvider = Provider<TokenStore>((_) => TokenStore());
final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.read(tokenStoreProvider)),
);

sealed class AuthState {
  const AuthState();
}

class AuthUnauthed extends AuthState {
  const AuthUnauthed();
}

class AuthCodeSent extends AuthState {
  final String phone;
  const AuthCodeSent(this.phone);
}

class AuthAuthed extends AuthState {
  final String userId;
  const AuthAuthed(this.userId);
}

class AuthController extends StateNotifier<AuthState> {
  AuthController(this._api, this._tokens) : super(const AuthUnauthed());
  final ApiClient _api;
  final TokenStore _tokens;

  Future<void> requestOtp(String phone) async {
    await _api.client.post('/auth/otp/request', data: {'phone': phone});
    state = AuthCodeSent(phone);
  }

  Future<void> verifyOtp(String phone, String code) async {
    final r = await _api.client
        .post('/auth/otp/verify', data: {'phone': phone, 'code': code});
    await _tokens.save(r.data['accessToken'], r.data['refreshToken']);
    state = AuthAuthed(r.data['user']['id'].toString());
  }

  void signOut() async {
    await _tokens.clear();
    state = const AuthUnauthed();
  }
}

final authControllerProvider =
    StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref.read(apiClientProvider), ref.read(tokenStoreProvider)),
);
