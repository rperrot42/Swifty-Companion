import 'package:flutter/material.dart';
import 'package:swifty_companion/models/project_user_dto.dart';
import 'package:swifty_companion/utils/intra_colors.dart';

class ProjetTile extends StatelessWidget {
  final ProjectUserDto _projetUser;


  const ProjetTile({super.key, required this._projetUser});
  @override
  Widget build(BuildContext context) {
    return ListTile(
      // Le statut dit où en est le projet, `validated` s'il est réussi :
      // un projet raté a le statut "finished" et validated == false.
      leading: switch ((_projetUser.status, _projetUser.validated)) {
        ("finished", true) => const Icon(Icons.check_circle, color: IntraColors.success),
        ("finished", false) => const Icon(Icons.cancel, color: IntraColors.fail),
        ("in_progress", _) => const Icon(Icons.timelapse, color: IntraColors.warning),
        ("searching_a_group", _) => const Icon(Icons.group, color: Colors.blue),
        ("waiting_for_correction", _) => const Icon(Icons.hourglass_empty, color: Colors.grey),
        _ => const Icon(Icons.help_outline, color: Colors.grey),
      },
      title: Text(_projetUser.project.name),
      subtitle: switch (_projetUser.markedAt) {
        final markedAt? => Text("${_projetUser.status} since ${markedAt.day}/${markedAt.month}/${markedAt.year}"),
        null => null,
      },
      trailing: switch (_projetUser.finalMark ) {
        final mark? => Text(
            mark.toString(),
            style: TextStyle(
              color: _projetUser.validated == true ? IntraColors.success : IntraColors.fail,
            ),
          ),
        null => null,
      },
    );
  }
}
