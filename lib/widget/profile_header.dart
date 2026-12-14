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
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          spacing: 16,
          children: [
            Column(
              children: [
                Text(
                  _userDto.displayname ?? _userDto.login,
                  style: textTheme.headlineSmall,
                ),
                Text(
                  _userDto.login,
                  style: textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Row(
              spacing: 16,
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Flexible: on a narrow screen the label wraps instead of overflowing.
                          Flexible(
                            child: Text(
                              "Correction points",
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            "${_userDto.correctionPoint}",
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Flexible: on a narrow screen the label wraps instead of overflowing.
                          Flexible(
                            child: Text(
                              "Wallet",
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            "${_userDto.wallet}",
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                      if (_userDto.email case final email?)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Flexible: on a narrow screen the label wraps instead of overflowing.
                            Flexible(
                              child: Text(
                                "Email",
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            // Flexible : un email trop long est coupé (…)
                            // au lieu de déborder de l'écran.
                            Flexible(
                              child: Text(
                                email,
                                style: textTheme.titleMedium,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      if (_userDto.phone case final phone?
                          when phone != "hidden")
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Flexible: on a narrow screen the label wraps instead of overflowing.
                            Flexible(
                              child: Text(
                                "Phone",
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Text(phone, style: textTheme.titleMedium),
                          ],
                        ),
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
