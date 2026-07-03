import 'package:app_keuangan/main_page.dart';
import 'package:flutter/material.dart';
import 'package:app_keuangan/db_helper.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  bool isLogin = false;

  //controllers:
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _konfirmasipassword = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            children: [
              Image.asset('images/banner1.png'),
              const SizedBox(height: 70,),
              TextField(
                controller: _username,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  icon: Icon(Icons.person),
                ),
              ), // TextField
              const SizedBox(height: 30,),
              TextField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  icon: Icon(Icons.lock),
                ),
              ), // TextField
              
              //menambahkan field konfirmasi password
              if (isLogin==false)...[
                const SizedBox(height: 30,),
                TextField(
                  controller: _konfirmasipassword,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Konfirmasi password' ,
                    icon: Icon(Icons.lock),
                  ),
                ), // TextField
              ],

              const SizedBox(height: 30,),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  foregroundColor: Colors.white,
                ),
                child: Text(isLogin? 'Login' : 'Registrasi'),
                onPressed: () async {
                  DbHelper _db = DbHelper();
                  if (isLogin) {
                    //logika untuk login:
                    bool loginSukses = await _db.checkLogin(_username.text, _password.text);
                    if (loginSukses) {
                      //masuk ke halaman utama
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const MainPage()));
                    } else {
                      //tampilkan pesan username/password salah
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Username atau Password salah!'),
                          backgroundColor: Colors.redAccent, // Memberi warna merah agar ter
                          duration: Duration(seconds: 2), // Pesan akan hilang dalam 2 detik
                        ), // SnackBar
                      );
                    }
                  } else {
                    //logika untuk registrasi:
                    if (_password.text == _konfirmasipassword.text && _username.text.isNotEmpty) {
                      await _db.register(_username.text, _password.text);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Registrasi berhasil! Anda sudah bisa login'),
                          backgroundColor: Colors.green,
                          duration: Duration(seconds: 2),
                        ), // SnackBar
                      );
                      //kembali ke mode login
                      setState(() {
                        isLogin=true;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Registrasi gagal! pastikan nama dan password sesuai ketentuan'),
                          backgroundColor: Colors.redAccent,
                          duration: Duration(seconds: 2),
                        ), // SnackBar
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: 25,),
              TextButton(
                onPressed: () {
                  setState(() {
                    isLogin = !isLogin;
                  });
                },
                child: Text(
                  isLogin? 'Belum punya akun? Registrasi'
                  : 'Sudah punya akun? Login'
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}