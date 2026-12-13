import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:swifty_companion/models/skill_dto.dart';
import 'package:swifty_companion/utils/text_rules.dart';

/// Noms courts pour les axes du radar : les noms de l'API sont trop longs
/// pour un écran de téléphone. Un skill absent de la table garde son nom
/// complet (voir `?? name` dans getTitle).
const Map<String, String> _shortSkillNames = {
  'Object-oriented programming': 'OOP',
  'Network & system administration': 'Network & sysadmin',
  'Adaptation & creativity': 'Creativity',
  'Group & interpersonal': 'Teamwork',
  'Imperative programming': 'Imperative',
  'Functional programming': 'Functional',
  'Company experience': 'Company',
  'Technology integration': 'Tech integration',
  'Parallel computing': 'Parallel',
};

class SkillTile extends StatelessWidget {
  final List<SkillDto> _listSkillDto;

  const SkillTile({super.key, required this._listSkillDto});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    if (_listSkillDto.length < 3)
      return SizedBox(height: 300,
      child: Text("impossible to print skill"));
    return SizedBox(
      height: 300,
      child: RadarChart(
        RadarChartData(
          titleTextStyle: textTheme.labelSmall,
          isMinValueAtCenter: true,
          titlePositionPercentageOffset: 0.1,
          // ① les formes
          dataSets: [
            // forme visible : les niveaux de l'étudiant (une valeur par axe)
            RadarDataSet(
              dataEntries: _listSkillDto
                  .map((s) => RadarEntry(value: s.level))
                  .toList(), // axe 2
              fillColor: Colors.teal.withValues(alpha: 0.3),
              borderColor: Colors.teal,
              borderWidth: 2,
            ),
            // forme invisible : fixe l'échelle (même nombre de valeurs !)
            RadarDataSet(
              dataEntries: List.generate(
                _listSkillDto.length,
                (i) => RadarEntry(value: i % 2 == 0 ? 0 : 20),
              ),
              fillColor: Colors.transparent,
              borderColor: Colors.transparent,
              entryRadius: 0,
            ),
          ],

          // ② le nom de chaque axe : appelé par la librairie, une fois par axe
          getTitle: (index, angle) {
            final skill = _listSkillDto[index];
            final name = _shortSkillNames[skill.name] ?? skill.name;
            // Le nom sur plusieurs lignes courtes, le niveau sur la dernière :
            // des noms étroits se chevauchent beaucoup moins.
            return RadarChartTitle(text: "${wrapWords(name, 12)}\n${skill.level}");
          },

          // ③ l'apparence
          radarShape: RadarShape.polygon,
          tickCount: 4, // 4 cercles de repère
          ticksTextStyle: const TextStyle(
            fontSize: 0,
          ), // cache les chiffres des repères
          radarBorderData: const BorderSide(color: Colors.grey),
          gridBorderData: const BorderSide(color: Colors.grey, width: 0.5),
          tickBorderData: const BorderSide(color: Colors.grey, width: 0.5),
        ),
      ),
    );
  }
}
