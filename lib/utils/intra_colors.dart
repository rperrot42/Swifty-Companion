import 'package:flutter/material.dart';

/// Les couleurs de l'intra 42, relevées dans ses variables CSS
/// (profile.intra.42.fr, le 11/12/2026). Le nom de la variable CSS
/// d'origine est indiqué en commentaire.
///
/// `abstract final class` : on ne peut ni l'instancier ni en hériter,
/// c'est juste un espace de noms pour des constantes
/// (comme une classe Java `final` avec un constructeur privé).
abstract final class IntraColors {
  // Couleur principale
  static const Color turquoise = Color(0xFF00BABC); // --theme-color
  static const Color turquoiseDark = Color(0xFF02807C); // --theme-color-dark
  static const Color turquoiseLight = Color(0xFF00ECEF); // --theme-color-light

  // États des projets
  static const Color success = Color(0xFF5CB85C); // --success-color
  static const Color fail = Color(0xFFD8636F); // --fail-color
  static const Color warning = Color(0xFFDF9539); // --warning-color

  // Thème sombre de l'intra
  static const Color background = Color(0xFF12141A); // --body-background-color
  static const Color container = Color(0xFF1D2028); // --container-background-color
  static const Color text = Color(0xFFF2F2F2); // --text-color
  static const Color secondaryText = Color(0xFFA8AEB9); // --secondary-text-color
}
