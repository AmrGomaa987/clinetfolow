import 'package:flutter/material.dart';
import 'package:clientflow/widgets/app_sidebar.dart';
import 'package:clientflow/widgets/app_top_bar.dart';

class MainLayout extends StatelessWidget {
  final String currentRoute;
  final String title;
  final Widget child;
  final Function(String) onNavigate;
  final VoidCallback onThemeToggle;

  const MainLayout({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.child,
    required this.onNavigate,
    required this.onThemeToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AppSidebar(
            currentRoute: currentRoute,
            onNavigate: onNavigate,
          ),
          Expanded(
            child: Column(
              children: [
                AppTopBar(
                  title: title,
                  onThemeToggle: onThemeToggle,
                ),
                Expanded(
                  child: child,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
