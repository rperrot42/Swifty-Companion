import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/models/cursus_user_dto.dart';
import 'package:swifty_companion/models/user_dto.dart';
import 'package:swifty_companion/widget/profile_avatar.dart';

import '../utils/level_rules.dart';

class ProfileHeader extends StatelessWidget {
  final Api42Service _api42Service;
  final UserDto _userDto;
  final CursusUserDto? _cursusUserDto;

  const ProfileHeader({
    super.key,
    required this._api42Service,
    required this._userDto,
    required this._cursusUserDto,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            Column(
              children: [
                Text(_userDto.login),
                Text(_userDto.displayname ?? _userDto.login),
              ],
            ),
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ProfileAvatar(
                    api42service: _api42Service,
                    url: _userDto.image?.versions?.medium,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("correction Point : ${_userDto.correctionPoint} "),
                      Text("correction Wallet : ${_userDto.wallet} "),
                      if (_userDto.email case final email?) Text(email),
                      if (_userDto.phone case final phone?
                          when phone != "hidden")
                        Text(phone),
                    ],
                  ),
                ),
              ],
            ),

            if (_cursusUserDto?.level case final level?)
              Stack(
                alignment: Alignment.center,
                children: [
                  LinearProgressIndicator(
                    value: level.percentage / 100,
                    minHeight: 20,
                  ),
                  Text("Level ${level.wholeLevel} - ${level.percentage} %"),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
