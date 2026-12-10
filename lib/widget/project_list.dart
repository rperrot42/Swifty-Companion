import 'package:flutter/material.dart';
import 'package:swifty_companion/models/project_user_dto.dart';
import 'package:swifty_companion/widget/project_tile.dart';

class ProjetList extends StatelessWidget {
  final int _cursusId;
  final List<ProjectUserDto> _projetUserList;
  final bool _projectIsFinished;

  const ProjetList({super.key, required this._cursusId, required this._projetUserList, this._projectIsFinished = false});

  @override
  Widget build(BuildContext context) {
    final projects = _projetUserList
        // « fini » se lit dans status (un projet raté est aussi "finished"),
        // pas dans validated qui dit seulement s'il est réussi.
        .where((p) =>
            p.cursusIds.contains(_cursusId) &&
            (p.status == "finished") == _projectIsFinished)
        .toList()
      ..sort((a, b) => switch ((a.markedAt, b.markedAt)) {
        (null, null) => 0,                      // deux en cours : égaux
        (null, _) => -1,                        // a en cours → a avant
        (_, null) => 1,                         // b en cours → b avant
        (final da?, final db?) => db.compareTo(da), // deux dates : la plus récente avant
      });

    return Card(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: Text("Projet List"),
          ),
          if (projects.isEmpty)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Text("Aucun projet à afficher"),
            )
          else
            ...projects.map((p) => ProjetTile(projetUser: p)).toList()
        ]
      ),
    );
  }
}
