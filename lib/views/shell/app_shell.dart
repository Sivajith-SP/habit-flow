import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app/theme/app_flow_tokens.dart';
import '../../controllers/habits/habits_bloc.dart';
import '../../controllers/habits/habits_state.dart';
import '../../controllers/statistics/statistics_bloc.dart';
import '../../controllers/statistics/statistics_event.dart';
import '../dashboard/dashboard_screen.dart';
import '../dashboard/widgets/add_habit_bottom_sheet.dart';
import '../habits/habit_screen.dart';
import '../settings/settings_screen.dart';
import '../statistics/statistics_screen.dart';
import 'bottom_nav_bar.dart';

/// Scope that allows descendant widgets to switch the active tab in [AppShell].
class AppShellScope extends InheritedWidget {
  final void Function(int index) selectTab;

  const AppShellScope({
    super.key,
    required this.selectTab,
    required super.child,
  });

  static AppShellScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppShellScope>();

  @override
  bool updateShouldNotify(AppShellScope oldWidget) => false;
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  late final List<Widget> _screens = [
    DashboardScreen(
      onNavigateToStats: () => _selectTab(2),
    ),
    const HabitsScreen(),
    const StatisticsScreen(),
    const SettingsScreen(),
  ];

  void _selectTab(int index) {
    if (index == 2) {
      context.read<StatisticsBloc>().add(const LoadStatistics());
    }
    setState(() {
      _currentIndex = index;
    });
  }

  void _openAddHabitSheet() {
    final habitsBloc = context.read<HabitsBloc>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 350),
      ),
      builder: (_) => BlocProvider.value(
        value: habitsBloc,
        child: const AddHabitBottomSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HabitsBloc, HabitsState>(
      listenWhen: (previous, current) => current is HabitsLoaded,
      listener: (context, state) {
        context.read<StatisticsBloc>().add(const LoadStatistics());
      },
      child: AppShellScope(
        selectTab: _selectTab,
        child: Scaffold(
          backgroundColor: context.flowTokens.background,
          extendBody: true,
          body: IndexedStack(
            index: _currentIndex,
            children: _screens,
          ),

          bottomNavigationBar: BottomNavBar(
            currentIndex: _currentIndex,
            onTap: _selectTab,
            onAddTap: _openAddHabitSheet,
          ),
        ),
      ),
    );
  }
}
