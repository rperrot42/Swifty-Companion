import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';

class ProfileAvatar extends StatefulWidget {
  final Api42Service _api42service;
  final String? url;

  const ProfileAvatar({
    super.key,
    required this._api42service,
    required this.url,
  });

  @override
  State<ProfileAvatar> createState() => _ProfilAvatarState();
}

class _ProfilAvatarState extends State<ProfileAvatar> {
  late final Future<Uint8List?> ?_imageFuture;

  @override
  void dispose() {
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    if (widget.url  case final url?)
      _imageFuture = widget._api42service.fetchImage(url);
    else
      _imageFuture = null;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _imageFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            width: 80,
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data case final data?) {
          return SizedBox(
            width: 80,
            height: 100,
            child: Image.memory(data, fit: BoxFit.cover),
          );
        }
        return SizedBox(
          width: 80,
          height: 100,
          child: Container(color: Colors.grey.shade300),
        );
      },
    );
  }
}
