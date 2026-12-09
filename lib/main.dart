import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/api/api_client.dart';
import 'package:swifty_companion/pages/search_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'auth/token_manager.dart';

Future<void> main() async {
  await dotenv.load();
  final ApiClient apiClient = ApiClient();
  final TokenManager tokenManager = TokenManager(apiClient);
  final Api42Service api42service = Api42Service(apiClient, tokenManager);
  runApp(MyApp(api42service: api42service));
}

class MyApp extends StatelessWidget {
  final Api42Service api42service;
  const MyApp({super.key, required this.api42service});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: SearchPage(api42service: api42service));
  }
}
