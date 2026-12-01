import 'package:flutter/material.dart';
import 'package:swifty_companion/exception/api_42_exception.dart';
import 'package:swifty_companion/auth/token_manager.dart';

class SearchPage extends StatefulWidget {
  final TokenManager tokenManager;
  const SearchPage({super.key, required this.tokenManager});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  late final TextEditingController _controller;
  String _login = "";

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  } // le crée

  //qua
  @override
  void dispose() {
    _controller.dispose();
    super.dispose(); // EN DERNIER
  }

  void pressed() async {
    setState(() {
      _login = _controller.value.text;
    });
    try {
      await widget.tokenManager.getValidToken();
    } on Api42Exception catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Swifty Companion")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _controller,
                decoration: InputDecoration(
                  labelText: 'Login',
                  border: OutlineInputBorder(),
                ),
              ),
              ElevatedButton(onPressed: pressed, child: Text("Rechercher")),
              if (_login.isNotEmpty) Text("Utilisateur recherché $_login"),
            ],
          ),
        ),
      ),
    );
  }
}
