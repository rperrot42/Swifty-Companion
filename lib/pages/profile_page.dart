import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/models/dto_rules.dart';

import '../models/cursus_user_dto.dart';
import '../models/user_dto.dart';
import '../widget/profile_header.dart';
import '../widget/project_list.dart';
import '../widget/skills_section.dart';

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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ProfileHeader(
            api42Service: widget._api42service,
            userDto: widget._user,
            cursusUserDto: _currentCursus,
          ),
          // Ex. un compte de staff sans cursus : on le dit au lieu d'une page vide.
          if (_currentCursus == null)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text("No cursus"),
            ),
          // Un menu avec un seul choix ne sert à rien.
          if (widget._user.cursusUsers.length > 1)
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
          if (_currentCursus?.skills case final skills?)
            SkillsSection(skills: skills),
          if (_currentCursus?.cursus.id case final cursusId?)
            Column(
              children: [
                Switch(value: _projectIsFinished, onChanged: change_switch),
                ProjetList(
                  cursusId: cursusId,
                  projetUserList: widget._user.projectsUsers,
                  projectIsFinished: _projectIsFinished,
                ),
              ],
            ),
        ],
      ),
    );
  }
}
