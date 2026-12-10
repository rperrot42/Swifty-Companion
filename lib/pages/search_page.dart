import 'package:flutter/material.dart';
import 'package:swifty_companion/api/api_42_service.dart';
import 'package:swifty_companion/exception/api_42_exception.dart';
import 'package:swifty_companion/pages/api_42_exception_message.dart';
import 'package:swifty_companion/pages/profile_page.dart';
import 'package:swifty_companion/widget/profile_avatar.dart';

import '../models/user_dto.dart';

class SearchPage extends StatefulWidget {
  final Api42Service api42service;
  const SearchPage({super.key, required this.api42service});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _controller = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  UserDto? _user;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final login = _controller.text.trim();
    if (login.isEmpty) {
      setState(() {
        _errorMessage = "The login can't be empty.";
        _user = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _user = null;
    });

    String? errorMessage;
    UserDto? user;
    try {
      user = await widget.api42service.fetchUser(login);
    } on Api42Exception catch (e) {
      errorMessage = e.userMessage;
    } catch (e, stackTrace) {
      debugPrint('Unexpected error: $e\n$stackTrace');
      errorMessage = 'Something went wrong. Please try again.';
    }

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _user = user;
      _errorMessage = errorMessage;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Swifty Companion")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _controller,
                decoration: const InputDecoration(
                  labelText: 'Login',
                  border: OutlineInputBorder(),
                ),
              ),
              ElevatedButton(
                onPressed: _isLoading ? null : _search,
                child: const Text("Rechercher"),
              ),
              if (_isLoading)
                const Text("chargement ...")
              else if (_user case final user?)
                Card(
                  child: ListTile(
                    leading: ProfileAvatar(
                      api42service: widget.api42service,
                      url: user.image?.versions?.medium,
                    ),
                    title: Text(user.login),
                    subtitle: Text(user.displayname ?? ''),
                    trailing: (const Icon(Icons.chevron_right)),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ProfilePage(
                          api42service: widget.api42service,
                          user: user,
                        ),
                      ),
                    ),
                  ),
                )
              else if (_errorMessage case final errorMessage?)
                Text(errorMessage),
            ],
          ),
        ),
      ),
    );
  }
}
