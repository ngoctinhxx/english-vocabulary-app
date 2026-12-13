import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_provider.dart';
import '../../shared/widgets/brand_visual.dart';
import '../../shared/widgets/feedback_panel.dart';
import '../detection/detection_screen.dart';
import '../vocabulary/saved_words_screen.dart';
import '../quiz/quiz_screen.dart';
import '../statistics/statistics_screen.dart';
import '../profile/profile_screen.dart';
import 'widgets/dashboard_stat.dart';
import 'widgets/learning_path.dart';
import '../vocabulary/flashcards_screen.dart';
import '../quiz/random_image_quiz_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppProvider>().loadDashboard();
    });
  }

  Future<void> open(Widget screen) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    if (mounted && context.read<AppProvider>().authenticated) {
      await context.read<AppProvider>().loadDashboard();
    }
  }

  void navigate(int index) {
    final screens = <Widget>[
      const HomeScreen(),
      const SavedWordsScreen(),
      const DetectionScreen(),
      const StatisticsScreen(),
      const ProfileScreen(),
      const FlashcardsScreen(),
      const RandomImageQuizScreen(),
    ];
    if (index != 0) open(screens[index]);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final wide = MediaQuery.sizeOf(context).width >= 1050;
    return Scaffold(
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: 0,
              onDestinationSelected: navigate,
              destinations: const [
                NavigationDestination(
                  icon: AppIcon(Icons.grid_view_rounded),
                  label: 'Trang chủ',
                ),
                NavigationDestination(
                  icon: AppIcon(Icons.bookmarks_outlined),
                  label: 'Từ vựng',
                ),
                NavigationDestination(
                  icon: AppIcon(Icons.add_a_photo_outlined),
                  label: 'Khám phá',
                ),
                NavigationDestination(
                  icon: AppIcon(Icons.bar_chart_rounded),
                  label: 'Tiến độ',
                ),
                NavigationDestination(
                  icon: AppIcon(Icons.person_outline_rounded),
                  label: 'Cá nhân',
                ),
              ],
            ),
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide) _sidebar(),
            Expanded(
              child: Column(
                children: [
                  _header(app, wide),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: app.loadDashboard,
                      child: LayoutBuilder(
                        builder: (context, constraints) => ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.all(wide ? 32 : 20),
                          children: [
                            Reveal(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'RẤT VUI ĐƯỢC GẶP BẠN',
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      fontSize: 10,
                                      letterSpacing: 1.8,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'Xin chào, ${app.user?['full_name'] ?? 'bạn'}',
                                    style: TextStyle(
                                      fontSize: wide ? 28 : 24,
                                      fontWeight: FontWeight.w800,
                                      height: 1.5,
                                      letterSpacing: -.7,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    'Một chút tò mò hôm nay. Thêm nhiều tự tin ngày mai.',
                                    style: TextStyle(
                                      color: AppColors.muted,
                                      height: 1.8,
                                    ),
                                  ),
                                  const SizedBox(height: 26),
                                  _hero(constraints.maxWidth),
                                  const SizedBox(height: 16),
                                  HoverSurface(
                                    color: const Color(0xFFFFF5E9),
                                    onTap: () =>
                                        open(const RandomImageQuizScreen()),
                                    child: const Padding(
                                      padding: EdgeInsets.all(22),
                                      child: Row(
                                        children: [
                                          AppIcon(
                                            Icons.bolt_rounded,
                                            color: AppColors.primary,
                                            size: 30,
                                          ),
                                          SizedBox(width: 14),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Trắc nghiệm ảnh A/B/C',
                                                  style: TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                SizedBox(height: 7),
                                                Text(
                                                  'Bóc tối đa 10 ảnh · 3 lựa chọn · 1 đáp án đúng',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: AppColors.muted,
                                                    height: 1.8,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          AppIcon(
                                            Icons.arrow_forward_rounded,
                                            color: AppColors.primary,
                                            size: 20,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  LearningPath(
                                    app: app,
                                    onDiscover: () =>
                                        open(const DetectionScreen()),
                                    onWords: () =>
                                        open(const SavedWordsScreen()),
                                    onQuiz: () => open(const QuizScreen()),
                                  ),
                                  const SizedBox(height: 12),
                                  HoverSurface(
                                    onTap: () => open(const FlashcardsScreen()),
                                    child: const Padding(
                                      padding: EdgeInsets.all(18),
                                      child: Row(
                                        children: [
                                          AppIcon(
                                            Icons.layers_outlined,
                                            color: AppColors.primary,
                                          ),
                                          SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Ôn nhanh bằng thẻ ghi nhớ',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                                SizedBox(height: 5),
                                                Text(
                                                  'Lật thẻ, nghe và nhớ từ trong bộ sưu tập của bạn.',
                                                  style: TextStyle(
                                                    color: AppColors.muted,
                                                    fontSize: 11,
                                                    height: 1.7,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          AppIcon(
                                            Icons.arrow_forward_rounded,
                                            color: AppColors.primary,
                                            size: 18,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  if (app.dashboardLoading)
                                    const Padding(
                                      padding: EdgeInsets.only(top: 16),
                                      child: LinearProgressIndicator(
                                        minHeight: 3,
                                      ),
                                    ),
                                  if (app.error != null)
                                    FeedbackPanel(
                                      message: app.error!,
                                      isError: true,
                                      onRetry: app.loadDashboard,
                                    ),
                                  const SizedBox(height: 30),
                                  _section(
                                    'Từng bước tiến bộ',
                                    'Mọi từ mới đều là một bước tiến.',
                                  ),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: DashboardStat(
                                          label: 'Từ đã lưu',
                                          value: app.stats['total_words'] ?? 0,
                                          icon: Icons.bookmarks_outlined,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: DashboardStat(
                                          label: 'Đang học',
                                          value:
                                              app.stats['learning_words'] ?? 0,
                                          icon: Icons.menu_book_rounded,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: DashboardStat(
                                          label: 'Đã thuộc',
                                          value:
                                              app.stats['mastered_words'] ?? 0,
                                          icon: Icons.verified_outlined,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 30),
                                  _section(
                                    'Góc học tập của bạn',
                                    'Chọn cách học phù hợp với bạn hôm nay.',
                                  ),
                                  const SizedBox(height: 16),
                                  LayoutBuilder(
                                    builder: (_, box) {
                                      final columns = box.maxWidth >= 680
                                          ? 3
                                          : 1;
                                      final width =
                                          (box.maxWidth - (columns - 1) * 14) /
                                          columns;
                                      return Wrap(
                                        spacing: 14,
                                        runSpacing: 14,
                                        children: [
                                          SizedBox(
                                            width: width,
                                            child: _learningCard(
                                              '01',
                                              'Bộ sưu tập từ vựng',
                                              '${app.savedWords.length} từ đang chờ bạn khám phá lại',
                                              Icons
                                                  .collections_bookmark_outlined,
                                              const Color(0xFFEFEDFF),
                                              AppColors.primary,
                                              () => open(
                                                const SavedWordsScreen(),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: width,
                                            child: _learningCard(
                                              '02',
                                              'Thử thách ôn tập',
                                              'Củng cố trí nhớ qua những câu hỏi ngắn',
                                              Icons.bolt_rounded,
                                              const Color(0xFFFFF0E6),
                                              const Color(0xFFCF8250),
                                              () => open(const QuizScreen()),
                                            ),
                                          ),
                                          SizedBox(
                                            width: width,
                                            child: _learningCard(
                                              '03',
                                              'Tiến độ học tập',
                                              'Nhìn lại hành trình và nhận gợi ý ôn tập',
                                              Icons.insights_rounded,
                                              const Color(0xFFEAF6EF),
                                              const Color(0xFF398C68),
                                              () => open(
                                                const StatisticsScreen(),
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                  ),
                                  const SizedBox(height: 24),
                                  _journey(app),
                                  const SizedBox(height: 28),
                                  const Center(
                                    child: Text(
                                      'ĐIỀU LỚN LAO BẮT ĐẦU TỪ MỘT TỪ NHỎ.',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 9,
                                        letterSpacing: 1.3,
                                        height: 1.8,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sidebar() => Container(
    width: 216,
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 30),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(right: BorderSide(color: AppColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 10),
          child: Row(
            children: [
              BrandMark(size: 36),
              SizedBox(width: 10),
              Text(
                'VocaLens',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Padding(
          padding: EdgeInsets.only(left: 57),
          child: Text(
            'VOCABULARY',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 8,
              letterSpacing: 2,
            ),
          ),
        ),
        const SizedBox(height: 46),
        const Padding(
          padding: EdgeInsets.only(left: 12),
          child: Text(
            'KHÔNG GIAN HỌC TẬP',
            style: TextStyle(
              fontSize: 9,
              color: AppColors.muted,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(height: 14),
        _nav(Icons.grid_view_rounded, 'Tổng quan', 0),
        _nav(Icons.bookmarks_outlined, 'Từ vựng của tôi', 1),
        _nav(Icons.layers_outlined, 'Thẻ ghi nhớ', 5),
        _nav(Icons.bolt_rounded, 'Trắc nghiệm ảnh A/B/C', 6),
        _nav(Icons.center_focus_strong_rounded, 'Khám phá qua ảnh', 2),
        _nav(Icons.insights_rounded, 'Tiến độ học tập', 3),
        _nav(Icons.person_outline_rounded, 'Tài khoản', 4),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.mint,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(
                Icons.lightbulb_outline_rounded,
                color: AppColors.primary,
                size: 25,
              ),
              SizedBox(height: 12),
              Text(
                'Bắt đầu từ điều quen thuộc.',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.6,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Chụp một đồ vật quanh bạn và học từ tiếng Anh của nó.',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  height: 1.8,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _nav(IconData icon, String title, int index) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: index == 0 ? AppColors.mint : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => navigate(index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          child: Row(
            children: [
              AppIcon(
                icon,
                size: 20,
                color: index == 0 ? AppColors.primary : AppColors.muted,
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: index == 0 ? FontWeight.w700 : FontWeight.w500,
                    color: index == 0 ? AppColors.primary : AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _header(AppProvider app, bool wide) => Container(
    padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 20, vertical: 18),
    decoration: const BoxDecoration(
      color: Colors.white,
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Row(
      children: [
        if (!wide) ...[const BrandMark(size: 32), const SizedBox(width: 10)],
        const Expanded(
          child: Text(
            'Không gian học tập',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        IconButton(
          onPressed: () => open(const ProfileScreen()),
          tooltip: 'Tài khoản',
          icon: CircleAvatar(
            radius: 19,
            backgroundColor: AppColors.mint,
            child: Text(
              (app.user?['full_name']?.toString().trim().isNotEmpty ?? false)
                  ? app.user!['full_name']
                        .toString()
                        .trim()
                        .substring(0, 1)
                        .toUpperCase()
                  : 'V',
              style: const TextStyle(
                color: AppColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _hero(double width) {
    final wide = width > 780;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .13),
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                Icons.auto_awesome_rounded,
                size: 13,
                color: AppColors.lime,
              ),
              SizedBox(width: 7),
              Flexible(
                child: Text(
                  'HỌC TỪ THẾ GIỚI THẬT',
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Thấy điều quen.\nHọc điều mới.',
          style: TextStyle(
            fontSize: wide ? 34 : 29,
            height: 1.4,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -.8,
          ),
        ),
        const SizedBox(height: 13),
        const Text(
          'Biến một bức ảnh thành bài học từ vựng.\nChọn ảnh, nghe phát âm và ghi nhớ theo cách của bạn.',
          style: TextStyle(color: Color(0xFFE5E0FF), fontSize: 12, height: 1.9),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => open(const DetectionScreen()),
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lime,
            foregroundColor: AppColors.ink,
          ),
          icon: const AppIcon(Icons.camera_alt_outlined, size: 18),
          label: const Text('Khám phá bằng ảnh'),
        ),
      ],
    );
    return Container(
      padding: EdgeInsets.all(wide ? 32 : 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF7564EF), Color(0xFF5040C7)],
        ),
      ),
      child: Row(
        children: [
          Expanded(child: content),
          if (wide) const SizedBox(width: 245, child: WordOrbit(compact: true)),
        ],
      ),
    );
  }

  Widget _section(String title, String subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          height: 1.6,
          letterSpacing: -.4,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        subtitle,
        style: const TextStyle(
          fontSize: 12,
          color: AppColors.muted,
          height: 1.7,
        ),
      ),
    ],
  );

  Widget _learningCard(
    String number,
    String title,
    String subtitle,
    IconData icon,
    Color tint,
    Color color,
    VoidCallback onTap,
  ) => HoverSurface(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: tint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: AppIcon(icon, color: color, size: 25),
              ),
              const Spacer(),
              Text(
                number,
                style: const TextStyle(
                  color: AppColors.border,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.muted,
              height: 1.8,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'Bắt đầu học',
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              AppIcon(Icons.arrow_forward_rounded, size: 17, color: color),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _journey(AppProvider app) {
    final total = (app.stats['total_words'] as num?)?.toDouble() ?? 0;
    final mastered = (app.stats['mastered_words'] as num?)?.toDouble() ?? 0;
    final progress = total == 0 ? 0.0 : (mastered / total).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const AppIcon(Icons.eco_outlined, color: AppColors.primary),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Vốn từ đang lớn lên',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, value, __) => ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: AppColors.primary,
                backgroundColor: AppColors.mint,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            total == 0
                ? 'Hành trình bắt đầu với từ đầu tiên. Hãy thử khám phá bằng ảnh!'
                : 'Bạn đã ghi nhớ ${mastered.toInt()} trong ${total.toInt()} từ đã lưu. Tiếp tục nhé!',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 11,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }
}
