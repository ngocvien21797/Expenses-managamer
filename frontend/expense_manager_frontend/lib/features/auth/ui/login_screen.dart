import 'package:flutter/material.dart';
import '../../../core/storage/auth_storage.dart';
import '../../../core/errors/app_exception.dart';
import '../data/auth_repo.dart';
import '../../home/ui/home_shell.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(text: "vien@test.com");
  final pass = TextEditingController(text: "123456");

  //final email = TextEditingController();
  //final pass = TextEditingController();

  bool loading = false;
  String? err;

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  Future<void> doLogin() async {
    setState(() {
      loading = true;
      err = null;
    });

    try {
      final result = await AuthRepo().login(
        email.text.trim(),
        pass.text.trim(),
      );

      await AuthStorage.saveToken(result.token);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeShell()),
      );
    } catch (e) {
      setState(() => err = (e is AppException) ? e.message : e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F4),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),

                    const Icon(
                      Icons.account_balance_wallet,
                      size: 56,
                      color: Colors.green,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      "Đăng nhập",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 24),

                    TextField(
                      controller: email,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: pass,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Mật khẩu",
                        border: OutlineInputBorder(),
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => loading ? null : doLogin(),
                    ),

                    if (err != null) ...[
                      const SizedBox(height: 12),
                      Text(err!, style: const TextStyle(color: Colors.red)),
                    ],

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: loading ? null : doLogin,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          loading ? "Đang đăng nhập..." : "Đăng nhập",
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextButton(
                      onPressed: loading
                          ? null
                          : () async {
                              final newEmail = await Navigator.push<String>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const RegisterScreen(),
                                ),
                              );

                              if (newEmail != null &&
                                  newEmail.trim().isNotEmpty) {
                                email.text = newEmail.trim();
                                pass.text = "";
                                setState(() => err = null);

                                if (!mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Đăng ký xong rồi, đăng nhập đi ",
                                    ),
                                  ),
                                );
                              }
                            },
                      child: const Text("Chưa có tài khoản? Đăng ký"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
