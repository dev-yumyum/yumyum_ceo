import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showThemeToggle;
  final Color? backgroundColor;

  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.showThemeToggle = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return AppBar(
      title: Text(title),
      leading: leading,
      backgroundColor: backgroundColor ?? Theme.of(context).colorScheme.inversePrimary,
      actions: [
        if (actions != null) ...actions!,
        if (showThemeToggle)
          PopupMenuButton<ThemeMode>(
            icon: Icon(
              themeProvider.isDarkMode
                  ? Icons.dark_mode
                  : themeProvider.isLightMode
                      ? Icons.light_mode
                      : Icons.brightness_auto,
            ),
            tooltip: '테마 변경',
            onSelected: (ThemeMode mode) {
              themeProvider.setThemeMode(mode);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: ThemeMode.light,
                child: Row(
                  children: [
                    Icon(
                      Icons.light_mode,
                      color: themeProvider.isLightMode
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '라이트 모드',
                      style: TextStyle(
                        color: themeProvider.isLightMode
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.dark,
                child: Row(
                  children: [
                    Icon(
                      Icons.dark_mode,
                      color: themeProvider.isDarkMode
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '다크 모드',
                      style: TextStyle(
                        color: themeProvider.isDarkMode
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: ThemeMode.system,
                child: Row(
                  children: [
                    Icon(
                      Icons.brightness_auto,
                      color: themeProvider.isSystemMode
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '시스템 설정',
                      style: TextStyle(
                        color: themeProvider.isSystemMode
                            ? Theme.of(context).colorScheme.primary
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
