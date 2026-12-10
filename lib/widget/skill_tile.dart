import 'package:flutter/material.dart';
import 'package:swifty_companion/models/skill_dto.dart';

import '../utils/level_rules.dart';

/// Une ligne = un skill : son nom, son niveau et le pourcentage
/// vers le niveau suivant (ce que demande le sujet).
class SkillTile extends StatelessWidget {
  final SkillDto _skill;

  const SkillTile({super.key, required this._skill});

  @override
  Widget build(BuildContext context) {
    final level = _skill.level;
    return ListTile(
      title: Text(_skill.name),
      subtitle: LinearProgressIndicator(value: level.percentage / 100),
      trailing: Text("Level ${level.wholeLevel} – ${level.percentage} %"),
    );
  }
}
