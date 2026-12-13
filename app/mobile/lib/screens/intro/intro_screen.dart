import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../shared/widgets/brand_visual.dart';

class IntroScreen extends StatefulWidget {
  const IntroScreen({required this.onComplete, super.key});
  final VoidCallback onComplete;
  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  Timer? timer;
  bool completed = false;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(milliseconds: 3400), finish);
  }

  void finish() {
    if (completed || !mounted) return;
    completed = true;
    timer?.cancel();
    widget.onComplete();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.primary,
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7564F1), Color(0xFF4536B4)],
        ),
      ),
      child: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 16,
              right: 20,
              child: TextButton(
                onPressed: finish,
                style: TextButton.styleFrom(foregroundColor: Colors.white),
                child: const Text('Bỏ qua'),
              ),
            ),
            Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 70,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Reveal(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BrandMark(light: true, size: 38),
                            SizedBox(width: 12),
                            Text(
                              'VocaLens',
                              style: TextStyle(
                                fontSize: 25,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        const WordOrbit(compact: true),
                        const SizedBox(height: 22),
                        const Text(
                          'Thế giới là\nlớp học của bạn.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 34,
                            height: 1.4,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Nhìn thấy. Khám phá. Ghi nhớ.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFDDD8FF),
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: 140,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: 1),
                            duration: const Duration(milliseconds: 3400),
                            builder: (_, value, __) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: LinearProgressIndicator(
                                value: value,
                                minHeight: 4,
                                color: AppColors.lime,
                                backgroundColor: Colors.white24,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Positioned(
              bottom: 22,
              left: 0,
              right: 0,
              child: Text(
                'VOCALENS',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 3,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
