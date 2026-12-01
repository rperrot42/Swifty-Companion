import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_client.dart';
import 'package:swifty_companion/pages/search_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'auth/token_manager.dart';

Future<void> main() async {
  await dotenv.load();
  final ApiClient apiClient = ApiClient();
  final TokenManager tokenManager = TokenManager(apiClient);
  runApp(MyApp(tokenManager: tokenManager));
}

class MyApp extends StatelessWidget {
  final TokenManager tokenManager;
  const MyApp({super.key, required this.tokenManager});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: SearchPage(tokenManager: tokenManager));
  }
}
