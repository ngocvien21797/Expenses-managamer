import 'package:flutter/material.dart';
import '../../../core/storage/auth_storage.dart';
import '../../../core/errors/app_exception.dart';
import '../../transactions/ui/tx_list_screen.dart';
import '../data/auth_repo.dart';
import '../../home/ui/home_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController(text: "vien@test.com");
  final pass = TextEditingController(text: "123456");
  bool loading = false;
  String? err;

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
      appBar: AppBar(title: const Text("Đăng nhập")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: email,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pass,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 16),
            if (err != null)
              Text(err!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : doLogin,
                child: Text(loading ? "Đang login..." : "Login"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
