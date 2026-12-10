import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:swifty_companion/models/skill_dto.dart';

class SkillsRadar extends StatelessWidget {
  final List<SkillDto> _listSkillDto;

  const SkillsRadar({super.key, required this._listSkillDto});

  @override
  Widget build(BuildContext context) {
    // Un radar a besoin d'au moins 3 axes : c'est SkillsSection qui
    // décide de ne pas l'afficher en dessous.
    return SizedBox(
      height: 300,
      child: RadarChart(
        RadarChartData(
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
            return RadarChartTitle(text: _listSkillDto[index].name);
          },

          // ③ l'apparence
          // Sans ça, fl_chart met au centre « min − un cran » et non 0 :
          // les formes seraient décalées vers l'extérieur.
          isMinValueAtCenter: true,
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
