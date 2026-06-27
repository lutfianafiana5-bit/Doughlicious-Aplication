
import 'package:app_keuangan/db_helper.dart';
import 'package:app_keuangan/dashboard.dart';
import 'package:flutter/material.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool isLogin = true;
  //controllers:
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _konfirmasi_password = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            children: [
              Image.asset('images/bakery.jpg'),
              SizedBox(height: 30,),
              TextField(
                controller: _username,
                decoration: InputDecoration(
                  labelText: 'Username',
                  icon: Icon(Icons.person),
                ),
              ),
              SizedBox(height: 25,),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password',
                  icon: Icon(Icons.lock),
              ),
              ),
        
              //FIELD KONFIRMASI PASSWORD (JIKA BUKAN LOGIN TAPI DAFTAR)
              if(isLogin==false)...[
                SizedBox(height: 25,),
                TextField(
                controller: _konfirmasi_password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password',
                  icon: Icon(Icons.lock),
              ),
              ),
              ],
        
              SizedBox(height: 30,),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white,
                ),
                child: Text(isLogin?'Login':'Register'),
                onPressed: () async {
                  DbHelper _db = DbHelper();
                  if (isLogin) {
                    //logika untuk login:
                    bool loginSukses = await _db.chekLogin(_username.text, _password.text);
                    if (loginSukses) {
                    //masuk ke halaman dashboard dengan username
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>Dashboard(username: _username.text)));
                      } else {
                    //tampilkan pesan username/password salah
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Username atau password anda salah!'),
                          backgroundColor: Colors.redAccent,
                          duration: Duration(seconds: 3),
                         ),
                      );
                    }
                  } else {
                    //logika untuk registrasi:
                    if (_password.text==_konfirmasi_password.text&&_username.text.isNotEmpty) {
                      await _db.register(_username.text, _password.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reegistrasi Berhasil! Anda sudah bisa login'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 3),
                         ),
                      );
                      //kembali ke mode login
                      setState(() {
                        isLogin=true;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Reegistrasi Gagal! Pastikan username dan password sesuai ketentuan'),
                          backgroundColor: Colors.redAccent,
                          duration: Duration(seconds: 3),
                         ),
                      );
                    }
                  }
        
                },
              ),
              SizedBox(height: 25,),
              TextButton(
                onPressed: () {
                  setState(() {
                   isLogin=!isLogin; 
                  }); 
                },
                child: Text(
                  isLogin
                  ?'Belum punya akun? Daftar'
                  :'Sudah punya akun? Masuk'
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
