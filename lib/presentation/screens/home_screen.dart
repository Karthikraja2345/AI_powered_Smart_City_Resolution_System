import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../presentation/providers/auth_provider.dart';
import '../../presentation/providers/issue_provider.dart';
import '../widgets/issue_card.dart';
import 'report_issue_screen.dart';
import 'my_issues_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const IssuesListScreen(),
    const ReportIssueScreen(),
    const DashboardScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textSecondary,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(AppIcons.myIssues),
            label: AppStrings.myIssues,
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.report),
            label: AppStrings.reportIssue,
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.dashboard),
            label: AppStrings.dashboard,
          ),
          BottomNavigationBarItem(
            icon: Icon(AppIcons.profile),
            label: AppStrings.profile,
          ),
        ],
      ),
    );
  }
}

class IssuesListScreen extends ConsumerWidget {
  const IssuesListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.myIssues),
      ),
      body: user == null
          ? const Center(child: CircularProgressIndicator())
          : Builder(
              builder: (context) {
                final issuesAsync = ref.watch(userIssuesProvider(user.id));

                return issuesAsync.when(
                  data: (issues) {
                    if (issues.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 80,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(height: 16),
                      Text(
                        AppStrings.noIssuesFound,
                        style: AppTextStyles.headline3.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: issues.length,
                itemBuilder: (context, index) {
                  final issue = issues[index];
                  return IssueCard(issue: issue);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Error: $error')),
          );
        },
      ),
    );
  }
}
