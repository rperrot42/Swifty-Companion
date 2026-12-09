import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/models/cursus_user_dto.dart';
import 'package:swifty_companion/models/user_dto.dart';

class ProfileHeader extends StatelessWidget {
  @override
  final Api42Service _api42Service;
  final UserDto _userDto;
  final CursusUserDto ?_cursusUserDto;

  ProfileHeader({super.key, required this._api42Service, required this._userDto, required this._cursusUserDto});

  @override
  Widget build(BuildContext context) {
    return AppBar(title: Text(_userDto.login),
      centerTitle: true);
  }
}