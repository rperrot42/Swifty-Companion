import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/models/dto_rules.dart';

import '../models/cursus_user_dto.dart';
import '../models/user_dto.dart';
import '../widget/profile_header.dart';
import '../widget/project_list.dart';
import '../widget/skill_tile.dart';

class ProfilePage extends StatefulWidget {
  final Api42Service _api42service;
  final UserDto _user;

  const ProfilePage({
    super.key,
    required this._api42service,
    required this._user,
  });

  @override
  State<ProfilePage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilePage> {
  CursusUserDto? _currentCursus;
  bool _projectIsFinished = true;

  @override
  void initState() {
    super.initState();
    _currentCursus = widget._user.defaultCursus;
  }

  void change_switch(bool change) {
    setState(() {
      _projectIsFinished = change;
    });
  }

  void changeCursus(CursusUserDto? cursusUserDto) {
    setState(() {
      _currentCursus = cursusUserDto;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget._user.login)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            DropdownButton(
              value: _currentCursus,
              items: widget._user.cursusUsers
                  .map(
                    (e) => DropdownMenuItem(
                      value: e,
                      child: Text("cursus ${e.cursus.name}"),
                    ),
                  )
                  .toList(),
              onChanged: changeCursus,
            ),
            ProfileHeader(
              api42Service: widget._api42service,
              userDto: widget._user,
              cursusUserDto: _currentCursus,
            ),
            if (_currentCursus?.skills case final skills?)
              Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: SkillTile(listSkillDto: skills),
                ),
              ),
            if (_currentCursus?.cursus.id case final cursusId?)
              Column(
                children: [
                  Row(
                    // Le libellé à gauche, le switch à droite.
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // Dit quelle liste est affichée, selon le switch.
                      // Flexible: on a narrow screen the text wraps
                      // instead of pushing the switch out of the screen.
                      Flexible(
                        child: Text(
                          _projectIsFinished
                              ? "Finished projects"
                              : "Projects in progress",
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      Switch(
                        value: _projectIsFinished,
                        onChanged: change_switch,
                      ),
                    ],
                  ),
                  ProjetList(
                    cursusId: cursusId,
                    projetUserList: widget._user.projectsUsers,
                    projectIsFinished: _projectIsFinished,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
