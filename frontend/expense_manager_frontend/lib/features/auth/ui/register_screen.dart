import 'package:flutter/material.dart';
import '../../../core/errors/app_exception.dart';
import '../data/auth_repo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameCtl = TextEditingController();
  final emailCtl = TextEditingController();
  final passCtl = TextEditingController();
  final pass2Ctl = TextEditingController();

  bool loading = false;
  String? err;

  @override
  void dispose() {
    nameCtl.dispose();
    emailCtl.dispose();
    passCtl.dispose();
    pass2Ctl.dispose();
    super.dispose();
  }

  bool _isEmailValid(String s) => s.contains("@") && s.contains(".");

  Future<void> doRegister() async {
    final name = nameCtl.text.trim();
    final email = emailCtl.text.trim();
    final pass = passCtl.text;
    final pass2 = pass2Ctl.text;

    setState(() => err = null);

    if (name.isEmpty) {
      setState(() => err = "Vui lòng nhập tên");
      return;
    }
    if (!_isEmailValid(email)) {
      setState(() => err = "Email không hợp lệ");
      return;
    }
    if (pass.length < 6) {
      setState(() => err = "Password tối thiểu 6 ký tự");
      return;
    }
    if (pass != pass2) {
      setState(() => err = "2 mật khẩu không khớp");
      return;
    }

    setState(() => loading = true);

    try {
      await AuthRepo().register(email: email, password: pass, name: name);

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Đăng ký thành công")));

      Navigator.pop(context, email);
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
                    const Icon(
                      Icons.person_add_alt,
                      size: 56,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      "Đăng Ký",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 24),

                    TextField(
                      controller: nameCtl,
                      decoration: const InputDecoration(
                        labelText: "Họ tên",
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: emailCtl,
                      decoration: const InputDecoration(
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email_outlined),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: passCtl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Mật khẩu",
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: pass2Ctl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: "Nhập lại mật khẩu",
                        prefixIcon: Icon(Icons.lock_outline),
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => loading ? null : doRegister(),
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
                        onPressed: loading ? null : doRegister,
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          loading ? "Đang đăng ký..." : "Tạo tài khoản",
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextButton(
                      onPressed: loading ? null : () => Navigator.pop(context),
                      child: const Text("Quay lại đăng nhập"),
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
