// pages/login.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import '../services/api_service.dart';
import '../widgets/custombutton.dart';
import '../widgets/customtextinput.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatterLogin extends StatefulWidget {
  @override
  _ChatterLoginState createState() => _ChatterLoginState();
}

class _ChatterLoginState extends State<ChatterLogin> {
  bool loggingin = false;
  String email = '';
  String password = '';
  @override
  void initState() {
    super.initState();
    checkSavedSession();
  }

  Future<void> checkSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getInt('userId');
    final username = prefs.getString('username');
    final emailSaved = prefs.getString('email');

    if (userId != null && username != null && emailSaved != null) {
      // Ya hay sesión guardada, redirigir al chat
      Navigator.pushReplacementNamed(
        context,
        '/chat',
        arguments: {
          'userId': userId,
          'username': username,
          'email': emailSaved,
        },
      );
    }
  }

  void loginUser() async {
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Por favor ingresa email y contraseña')),
      );
      return;
    }

    setState(() => loggingin = true);

    try {
      final response = await ApiService.post('users/login', {
        'email': email,
        'password': password,
      });

      setState(() => loggingin = false);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Guardar datos en local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('userId', data['id']);
        await prefs.setString('username', data['email'].split('@')[0]);
        await prefs.setString('email', data['email']);
        Navigator.pushReplacementNamed(
          context,
          '/chat',
          arguments: {
            'userId': data['id'],
            'username': data['email'].split('@')[0],
            'email': data['email'],
          },
        );
      } else {
        final error = jsonDecode(response.body)['message'];
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error ?? 'Error al iniciar sesión')),
        );
      }
    } catch (e) {
      setState(() => loggingin = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error de conexión: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: loggingin,
      child: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'CHAT-Z',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.deepPurple[900],
                  ),
                ),
                SizedBox(height: 30),
                CustomTextInput(
                  hintText: 'Email',
                  leading: Icons.mail,
                  keyboard: TextInputType.emailAddress,
                  userTyped: (val) => email = val,
                ),
                SizedBox(height: 10),
                CustomTextInput(
                  hintText: 'Password',
                  leading: Icons.lock,
                  obscure: true,
                  userTyped: (val) => password = val,
                ),
                SizedBox(height: 30),
                CustomButton(
                  text: 'Login',
                  mainColor: Colors.deepPurple,
                  accentColor: Colors.white,
                  onpress: loginUser,
                ),
                SizedBox(height: 10),
                GestureDetector(
                  onTap: () =>
                      Navigator.pushReplacementNamed(context, '/signup'),
                  child: Text('', style: TextStyle(color: Colors.deepPurple)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
