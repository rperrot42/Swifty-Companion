import 'package:swifty_companion/auth/token_manager.dart';

import 'api_client.dart';

class Api42Service {
  final ApiClient apiClient;
  final TokenManager tokenManager;

  Api42Service(this.apiClient, this.tokenManager);

  Future<> getProfil(String name) async{
    String token = await tokenManager.getValidToken();
  }

}