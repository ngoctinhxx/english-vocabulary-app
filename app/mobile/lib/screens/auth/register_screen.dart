import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../core/theme/app_theme.dart';
import 'widgets/auth_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController(),
      username = TextEditingController(),
      password = TextEditingController(),
      confirm = TextEditingController();
  String? localError;
  @override
  void dispose() {
    name.dispose();
    username.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return AuthShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const AppIcon(Icons.arrow_back_rounded, size: 18),
              label: const Text('Đăng nhập'),
            ),
          ),
          const Text(
            'Bắt đầu hành trình mới',
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Tạo tài khoản để lưu lại những điều bạn học được.',
            style: TextStyle(color: AppColors.muted, height: 1.8),
          ),
          const SizedBox(height: 26),
          const Text('Đăng ký', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 16),
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Họ và tên'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: username,
            decoration: const InputDecoration(labelText: 'Tên đăng nhập'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: password,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Mật khẩu (ít nhất 6 ký tự)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: confirm,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Nhập lại mật khẩu'),
          ),
          if (localError != null || app.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                localError ?? app.error!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: app.busy
                ? null
                : () async {
                    setState(() => localError = null);
                    if ([
                      name.text,
                      username.text,
                      password.text,
                    ].any((v) => v.trim().isEmpty)) {
                      setState(
                        () => localError = 'Vui lòng nhập đủ thông tin.',
                      );
                      return;
                    }
                    if (password.text.length < 6) {
                      setState(
                        () => localError = 'Mật khẩu cần ít nhất 6 ký tự.',
                      );
                      return;
                    }
                    if (password.text != confirm.text) {
                      setState(
                        () => localError = 'Mật khẩu xác nhận không khớp.',
                      );
                      return;
                    }
                    if (await app.register(
                          name.text.trim(),
                          username.text.trim(),
                          password.text,
                        ) &&
                        context.mounted) {
                      Navigator.pop(context);
                    }
                  },
            child: const Text('Tạo tài khoản'),
          ),
        ],
      ),
    );
  }
}
