import 'package:material_ui/material_ui.dart';

import '../providers/genie_store.dart';

/// Protects private pages by requiring an authenticated [GenieStore] session.
class AuthGuard extends StatelessWidget {
  const AuthGuard({
    super.key,
    required this.store,
    required this.protectedChild,
    required this.unauthenticatedBuilder,
  });

  final GenieStore store;
  final Widget protectedChild;
  final WidgetBuilder unauthenticatedBuilder;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (!store.isAuthenticated) {
          return unauthenticatedBuilder(context);
        }
        return protectedChild;
      },
    );
  }
}
