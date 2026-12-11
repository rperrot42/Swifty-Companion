import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/api/api_client.dart';
import 'package:swifty_companion/pages/search_page.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'auth/token_manager.dart';
import 'utils/intra_colors.dart';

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
    return MaterialApp(
      theme: _buildTheme(
        // Thème clair : `primary` est forcé pour avoir le turquoise exact
        // de l'intra sur les éléments principaux (barre de niveau, switch…).
        ColorScheme.fromSeed(
          seedColor: IntraColors.turquoise,
          primary: IntraColors.turquoise,
        ),
      ),
      // Thème sombre : même graine, Flutter adapte les fonds et les textes.
      // Utilisé automatiquement si le téléphone est en mode sombre.
      darkTheme: _buildTheme(
        ColorScheme.fromSeed(
          seedColor: IntraColors.turquoise,
          brightness: Brightness.dark,
        ),
      ),
      home: SearchPage(api42service: api42service),
    );
  }
}

/// Le même ThemeData pour le clair et le sombre : seules les couleurs
/// changent. fromSeed a calculé toute la palette ; on choisit ici quel
/// rôle sert de fond à quoi.
ThemeData _buildTheme(ColorScheme scheme) {
  return ThemeData(
    colorScheme: scheme,
    // Le fond de toutes les pages.
    scaffoldBackgroundColor: scheme.surface,
    // Le fond des blocs (Card) : un cran plus marqué que la page,
    // pour qu'ils s'en détachent sans couleur vive.
    cardTheme: CardThemeData(color: scheme.surfaceContainerHigh),
  );
}
