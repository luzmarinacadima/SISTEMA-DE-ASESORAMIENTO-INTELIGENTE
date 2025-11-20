import 'package:chatia/widgets/custombutton.dart';
import 'package:chatia/widgets/customtextinput.dart';
import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

class ChatterSignUp extends StatefulWidget {
  @override
  _ChatterSignUpState createState() => _ChatterSignUpState();
}

class _ChatterSignUpState extends State<ChatterSignUp> {
  final _auth = FirebaseAuth.instance;
  String? email;
  String? password;
  String? name;
  bool signingup = false;

  void showFlushbar(String title, String message) {
    Flushbar(
      title: title,
      message: message,
      duration: Duration(seconds: 3),
      backgroundColor: Colors.deepPurple[900]!,
    ).show(context);
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: signingup,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Container(
            height: MediaQuery.of(context).size.height,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Hero(
                    tag: 'heroicon',
                    child: Icon(
                      Icons.textsms,
                      size: 120,
                      color: Colors.deepPurple[900],
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.02),
                  Hero(
                    tag: 'HeroTitle',
                    child: Text(
                      'Chatter',
                      style: TextStyle(
                        color: Colors.deepPurple[900],
                        fontFamily: 'Poppins',
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.01),
                  CustomTextInput(
                    hintText: 'Name',
                    leading: Icons.text_format,
                    obscure: false,
                    userTyped: (value) {
                      name = value;
                    },
                  ),
                  SizedBox(height: 10),
                  CustomTextInput(
                    hintText: 'Email',
                    leading: Icons.mail,
                    keyboard: TextInputType.emailAddress,
                    obscure: false,
                    userTyped: (value) {
                      email = value;
                    },
                  ),
                  SizedBox(height: 10),
                  CustomTextInput(
                    hintText: 'Password',
                    leading: Icons.lock,
                    keyboard: TextInputType.visiblePassword,
                    obscure: true,
                    userTyped: (value) {
                      password = value;
                    },
                  ),
                  SizedBox(height: 30),
                  Hero(
                    tag: 'signupbutton',
                    child: CustomButton(
                      onpress: () async {
                        if (name != null &&
                            email != null &&
                            password != null &&
                            name!.trim().isNotEmpty &&
                            email!.trim().isNotEmpty &&
                            password!.trim().isNotEmpty) {
                          setState(() {
                            signingup = true;
                          });
                          try {
                            final UserCredential newUser = await _auth
                                .createUserWithEmailAndPassword(
                                  email: email!.trim(),
                                  password: password!.trim(),
                                );

                            if (newUser.user != null) {
                              await newUser.user!.updateDisplayName(
                                name!.trim(),
                              );
                              await newUser.user!
                                  .reload(); // refresca el usuario
                              Navigator.pushReplacementNamed(context, '/chat');
                            }
                          } on FirebaseAuthException catch (e) {
                            setState(() {
                              signingup = false;
                            });
                            showFlushbar('Signup Failed', e.message ?? e.code);
                          } catch (e) {
                            setState(() {
                              signingup = false;
                            });
                            showFlushbar('Signup Failed', e.toString());
                          }
                        } else {
                          showFlushbar(
                            'Signup Failed',
                            'All fields are required.',
                          );
                        }
                      },
                      text: 'sign up',
                      accentColor: Colors.white,
                      mainColor: Colors.deepPurple,
                    ),
                  ),
                  SizedBox(height: 5),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: Text(
                      'or log in instead',
                      style: TextStyle(
                        fontFamily: 'Poppins',
                        fontSize: 12,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                  Hero(
                    tag: 'footer',
                    child: Text(
                      'Made with ♥ by ishandeveloper',
                      style: TextStyle(fontFamily: 'Poppins'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
