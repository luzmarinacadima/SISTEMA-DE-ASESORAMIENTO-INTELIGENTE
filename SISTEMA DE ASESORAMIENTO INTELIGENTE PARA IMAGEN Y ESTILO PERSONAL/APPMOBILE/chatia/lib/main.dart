// main.dart
import 'package:flutter/material.dart';
import 'pages/login.dart';
import 'pages/signup.dart';
import 'pages/chatterScreen.dart';

void main() => runApp(ChatterApp());

class ChatterApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CHAT-Z',
      theme: ThemeData(
        textTheme: TextTheme(bodyLarge: TextStyle(fontFamily: 'Poppins')),
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => ChatterLogin(),
        '/signup': (context) => ChatterSignUp(),
        '/chat': (context) => ChatterScreenWrapper(),
      },
    );
  }
}

// -------------------------
// Wrapper para pasar argumentos
// -------------------------
class ChatterScreenWrapper extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

    if (args == null ||
        args['userId'] == null ||
        args['username'] == null ||
        args['email'] == null) {
      return Scaffold(
        body: Center(child: Text('Error: no se recibieron datos del usuario')),
      );
    }

    return ChatterScreen(
      userId: args['userId'],
      username: args['username'],
      email: args['email'],
    );
  }
}
