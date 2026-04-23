import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class MainShell extends ConsumerWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  static const _tabs = [
    (Icons.home_outlined, Icons.home, 'Home', '/home'),
    (Icons.map_outlined, Icons.map, 'Spots', '/spots'),
    (Icons.add_circle_outline, Icons.add_circle, 'Create', '/create'),
    (Icons.chat_bubble_outline, Icons.chat_bubble, 'Messages', '/messages'),
    (Icons.person_outline, Icons.person, 'Profile', '/profile'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;

    // Determine active index from current location
    final location = GoRouterState.of(context).uri.path;
    int activeIndex = 0;
    for (int i = 0; i < _tabs.length; i++) {
      if (location.startsWith(_tabs[i].$4)) {
        activeIndex = i;
        break;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, -2))],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(_tabs.length, (i) {
                final tab = _tabs[i];
                final isActive = i == activeIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.go(tab.$4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Create tab gets special treatment
                        if (i == 2)
                          Container(
                            width: 46, height: 46,
                            decoration: BoxDecoration(color: primary, shape: BoxShape.circle),
                            child: const Icon(Icons.add, color: Colors.white, size: 26),
                          )
                        else ...[
                          Icon(
                            isActive ? tab.$2 : tab.$1,
                            color: isActive ? primary : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                            size: 24,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tab.$3,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                              color: isActive ? primary : theme.colorScheme.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
