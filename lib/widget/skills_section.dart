import 'package:flutter/material.dart';
import 'package:swifty_companion/models/skill_dto.dart';

import 'skill_tile.dart';
import 'skills_radar.dart';

/// La carte « Skills » : le radar (s'il a assez d'axes) puis la liste.
class SkillsSection extends StatelessWidget {
  final List<SkillDto> _skills;

  const SkillsSection({super.key, required this._skills});

  @override
  Widget build(BuildContext context) {
    // Une copie triée : on ne modifie pas la liste du DTO.
    final skills = _skills.toList()..sort((a, b) => b.level.compareTo(a.level));

    return Card(
      child: Column(
        children: [
          const Padding(padding: EdgeInsets.all(8.0), child: Text("Skills")),
          if (skills.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("No skills"),
            )
          else ...[
            // Un radar a besoin d'au moins 3 axes.
            if (skills.length >= 3) SkillsRadar(listSkillDto: skills),
            ...skills.map((s) => SkillTile(skill: s)),
          ],
        ],
      ),
    );
  }
}
