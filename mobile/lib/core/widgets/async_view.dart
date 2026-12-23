import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../errors/app_exception.dart';
import 'app_feedback.dart';

/// Renders the loading/error/data states of an [AsyncValue] consistently.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    required this.value,
    required this.builder,
    super.key,
    this.onRetry,
    this.loadingLabel,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return value.when(
      data: builder,
      loading: () => AppLoadingIndicator(label: loadingLabel),
      error: (error, _) => AppErrorState(
        message: error is AppException
            ? error.localizedMessage(l10n)
            : error.toString(),
        retryLabel: l10n.tryAgain,
        onRetry: onRetry,
      ),
    );
  }
}
