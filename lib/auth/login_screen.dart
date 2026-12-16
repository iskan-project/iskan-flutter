import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late TextEditingController _gmailText;
  late TextEditingController _passText;
  late TapGestureRecognizer _tabGestureRecognizer;
  String? _gmailError;
  String? _passError;



  @override
  void initState() {
    super.initState();
    _gmailText = TextEditingController();
    _passText = TextEditingController();
    _tabGestureRecognizer = TapGestureRecognizer()..onTap =navigateToRegisterScreen ;
  }
  void navigateToRegisterScreen(){
    Navigator.pushNamed(context, "/register_screen");
  }
  @override
  void dispose() {
    _passText.dispose();
    _gmailText.dispose();
    _tabGestureRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          'LOGIN',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Welcome Back - ", style: TextStyle(fontSize: 26)),
            Text(
              " Enter your email and passwrd ",
              style: TextStyle(fontSize: 14),
            ),
            SizedBox(height: 11),
            // ========== EMAIL FIELD ==========
            TextField(
              controller: _gmailText,
              keyboardType: TextInputType.emailAddress,
              maxLength: 100,
              minLines: 1,
              maxLines: 3,
              // 🔧 مسح الخطأ عند كتابة النص
              onChanged: (String value) {
                if (value.isNotEmpty && _gmailError != null) {
                  setState(() {
                    _gmailError = null;
                  });
                }
                print("value =$value");
              },
              decoration: InputDecoration(
                errorText: _gmailError,
                hintText: "Email",
                prefixIcon: Icon(Icons.email),
                suffix: Icon(Icons.check, color: Colors.blue, size: 28),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.red,
                    width: 1,
                    style: BorderStyle.solid,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.blue,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
              ),
            ),
            SizedBox(height: 11),
            // ========== PASSWORD FIELD ==========
            TextField(
              controller: _passText,
              obscureText: true,
              obscuringCharacter: '*',
              // 🔧 مسح الخطأ عند كتابة النص
              onChanged: (String value) {
                if (value.isNotEmpty && _passError != null) {
                  setState(() {
                    _passError = null;
                  });
                }
              },
              decoration: InputDecoration(
                errorText: _passError,
                hintText: "PassWord",
                prefixIcon: Icon(Icons.lock),
                suffix: Icon(Icons.check, color: Colors.blue, size: 28),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.red,
                    width: 1,
                    style: BorderStyle.solid,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(
                    color: Colors.blue,
                    width: 2,
                    style: BorderStyle.solid,
                  ),
                ),
              ),
            ),
            SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  performLogin();
                });

              },
              child: Text(
                "Login",
                style: TextStyle(color: Colors.white, fontSize: 26),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(double.infinity, 50),
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ),
            SizedBox(height: 10,),
            Center(
              child: RichText(text: TextSpan(
                text: 'Don,t have an account',
                style: TextStyle(color: Colors.black26),
                children:<InlineSpan>[

                  TextSpan(text: '  '),
                  TextSpan(recognizer: _tabGestureRecognizer,text: 'Start new',style: TextStyle(color: Colors.blue),)
                ]

              )),
            )

          ],
        ),
      ),
    );
  }

  bool checkData() {
    if (_gmailText.text.isEmpty && _passText.text.isEmpty) {
      _chechFieldsError();
      return true;
    } else {
      _chechFieldsError();
      return false;
    }
  }

  void performLogin() {
    if (!checkData()) {
      login();
    }
  }

  void _chechFieldsError() {
    setState(() {
      _gmailError = _gmailText.text.isEmpty ? 'Enter your Gmail' : null;
      _passError = _passText.text.isEmpty ? 'Enter your password' : null;
    });
  }

  void login() {
    showSnackBar();
    Future.delayed(Duration(seconds: 3),(){
      Navigator.pushReplacementNamed(context,'/main_screen');
    });
  }
  void showSnackBar(){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'تم تسجيل الدخول بنجاح',
          style: TextStyle(fontSize: 16, color: Colors.white),
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,  // تطفو فوق الـ content
        margin: EdgeInsets.all(10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}