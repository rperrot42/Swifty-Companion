/// Coupe [text] en plusieurs lignes d'au plus [maxChars] caractères,
/// sans jamais couper un mot (un mot plus long que [maxChars] reste
/// entier sur sa ligne).
///
/// Exemple avec 12 : "Network & system administration"
/// → "Network &\nsystem\nadministration".
String wrapWords(String text, int maxChars) {
  final lines = <String>[];
  var current = '';

  for (final word in text.split(' ')) {
    if (current.isEmpty) {
      current = word;
    } else if (current.length + 1 + word.length <= maxChars) {
      current = '$current $word'; // le mot tient sur la ligne en cours
    } else {
      lines.add(current); // ligne pleine : on la ferme
      current = word;
    }
  }
  if (current.isNotEmpty) {
    lines.add(current);
  }
  return lines.join('\n');
}
