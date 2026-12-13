import '../icons/app_icon.dart';

import 'package:material_ui/material_ui.dart';

class FeedbackPanel extends StatelessWidget {
  const FeedbackPanel({
    required this.message,
    this.onRetry,
    this.isError = false,
    super.key,
  });
  final String message;
  final VoidCallback? onRetry;
  final bool isError;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(vertical: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: isError
          ? Theme.of(context).colorScheme.errorContainer
          : Theme.of(context).colorScheme.primaryContainer,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(isError ? Icons.error_outline : Icons.info_outline),
        const SizedBox(width: 12),
        Expanded(child: Text(message)),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Thử lại')),
      ],
    ),
  );
}
