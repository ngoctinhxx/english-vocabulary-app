import '../../shared/icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../shared/widgets/feedback_panel.dart';
import '../../shared/widgets/learning_layout.dart';
import 'widgets/session_chart.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});
  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  List<dynamic>? recommendations, history;
  String? error;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (mounted) setState(() => error = null);
    try {
      final api = context.read<AppProvider>().api;
      final values = await Future.wait([
        api.recommendations(),
        api.quizHistory(),
      ]);
      recommendations = values[0];
      history = values[1];
    } catch (e) {
      error = e.toString();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<AppProvider>().stats;
    return Scaffold(
      appBar: AppBar(title: const Text('Tiến độ học tập')),
      body: ContentWidth(
        child: error != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: FeedbackPanel(
                    message: error!,
                    isError: true,
                    onRetry: load,
                  ),
                ),
              )
            : recommendations == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Card(
                          'Lượt ôn',
                          '${stats['quiz_attempts'] ?? 0}',
                          Icons.quiz,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Card(
                          'Chính xác',
                          '${(((stats['accuracy'] ?? 0) as num) * 100).round()}%',
                          Icons.track_changes,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SessionChart(sessions: history ?? []),
                  const SizedBox(height: 16),
                  Text(
                    'Từ cần ôn',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (recommendations!.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Hãy lưu từ vựng để nhận gợi ý.'),
                      ),
                    ),
                  ...recommendations!
                      .take(10)
                      .map(
                        (item) => Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: item['priority'] == 'high'
                                  ? Colors.red.shade100
                                  : Colors.amber.shade100,
                              child: AppIcon(
                                item['priority'] == 'high'
                                    ? Icons.priority_high
                                    : Icons.schedule,
                              ),
                            ),
                            title: Text(
                              item['vocabulary']['word'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              '${item['vocabulary']['meaning_vi']}\n${item['reason']}',
                            ),
                            isThreeLine: true,
                          ),
                        ),
                      ),
                  const SizedBox(height: 16),
                  Text(
                    'Lịch sử gần đây',
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (history!.isEmpty) const Text('Chưa có lượt ôn tập.'),
                  ...history!
                      .take(5)
                      .map(
                        (item) => ListTile(
                          leading: const AppIcon(Icons.history),
                          title: Text(
                            '${item['correct_answers']}/${item['total_questions']} câu đúng',
                          ),
                          subtitle: Text(
                            '${item['mode'] == 'random_images' ? 'Ảnh A/B/C' : 'Ôn từ đã lưu'} · ${item['created_at']?.toString().substring(0, 10) ?? ''}',
                          ),
                        ),
                      ),
                ],
              ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title, value;
  final IconData icon;
  const _Card(this.title, this.value, this.icon);
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          AppIcon(icon, color: Theme.of(context).colorScheme.primary),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(title),
        ],
      ),
    ),
  );
}
