import 'dart:async';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:swifty_companion/api/api_client.dart';
import 'package:swifty_companion/exception/api_42_exception.dart';
import 'package:swifty_companion/api/api_config.dart';

class TokenManager {
  String? _accessToken;
  DateTime? _expireAt;
  bool _isFetchingToken = false;
  final ApiClient _apiClient;

  TokenManager(this._apiClient);

  Future<String> _fetchToken() async {
    try {
      _isFetchingToken = true;

      final Map<String, dynamic> data = await _apiClient.request(
        HttpMethod.post,
        ApiPaths.createTokenPath,
        body: {
          'grant_type': 'client_credentials',
          'client_id': dotenv.get('API_42_UID'),
          'client_secret': dotenv.get('API_42_SECRET'),
        },
      );
      if (data case {'access_token': String token, 'expires_in': int seconds}) {
        _accessToken = token;
        _expireAt = DateTime.now().add(Duration(seconds: seconds));
        print("nouveau token");
        return token;
      } else {
        throw const InvalidResponseException.invalidFields([
          'access_token',
          'expires_in',
        ]);
      }
    } finally {
      _isFetchingToken = false;
    }
  }

  Future<String> getValidToken() async {
    if (_tokenIsOld()) {
      if (_isFetchingToken) {
        while (_isFetchingToken == true)
          await Future.delayed(const Duration(milliseconds: 1));
        final String? token = _accessToken;
        if (!_tokenIsOld() && token != null) return token;
      }
      return await _fetchToken();
    }

    final String? token = _accessToken;
    if (!_tokenIsOld() && token != null) return token;
    return await _fetchToken();
  }

  bool _tokenIsOld() {
    DateTime? expireIn = _expireAt;
    return expireIn == null ||
        DateTime.now().isAfter(expireIn.subtract(const Duration(seconds: 60)));
  }
}
