import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import 'widgets/auth_shell.dart';
import '../../providers/app_provider.dart';
import '../../shared/widgets/feedback_panel.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final username = TextEditingController(), password = TextEditingController();
  bool _hidePassword = true;
  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    await context.read<AppProvider>().login(
      username.text.trim(),
      password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    return AuthShell(
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Chào mừng trở lại',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                height: 1.5,
                letterSpacing: -.6,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Sẵn sàng khám phá thêm điều mới hôm nay?',
              style: TextStyle(color: AppColors.muted, height: 1.8),
            ),
            const SizedBox(height: 32),
            TextFormField(
              controller: username,
              enabled: !app.busy,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nhập tên đăng nhập của bạn.'
                  : null,
              decoration: const InputDecoration(
                labelText: 'Tên đăng nhập',
                prefixIcon: AppIcon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: password,
              enabled: !app.busy,
              obscureText: _hidePassword,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                if (!app.busy) submit();
              },
              validator: (value) => value == null || value.isEmpty
                  ? 'Nhập mật khẩu của bạn.'
                  : null,
              decoration: InputDecoration(
                labelText: 'Mật khẩu',
                prefixIcon: const AppIcon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  tooltip: _hidePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                  icon: AppIcon(
                    _hidePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            if (app.error != null)
              FeedbackPanel(message: app.error!, isError: true),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: app.busy ? null : submit,
              child: app.busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Đăng nhập'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: app.busy
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const RegisterScreen(),
                      ),
                    ),
              child: const Text('Chưa có tài khoản? Đăng ký'),
            ),
          ],
        ),
      ),
    );
  }
}
