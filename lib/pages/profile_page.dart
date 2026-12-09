import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/models/dto_rules.dart';

import '../models/cursus_user_dto.dart';
import '../models/user_dto.dart';
import '../widget/profile_header.dart';

class ProfilePage extends StatefulWidget{
  final Api42Service _api42service;
  final UserDto _user;

  const ProfilePage({super.key, required this._api42service, required this._user});

  @override
  State<ProfilePage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilePage>{
  CursusUserDto? _currentCursus;

  @override
  void initState() {
    super.initState();
    _currentCursus = widget._user.defaultCursus;
  }

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Scaffold(body: ProfileHeader(api42Service: widget._api42service, userDto: widget._user, cursusUserDto: _currentCursus));
  }
}