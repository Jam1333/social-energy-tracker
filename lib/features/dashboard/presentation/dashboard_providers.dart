import 'package:flutter_riverpod/legacy.dart';

enum DashboardTab { home, people, insights }

final dashboardTabProvider = StateProvider<DashboardTab>((ref) => DashboardTab.home);
