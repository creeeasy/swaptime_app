import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'home_controller.dart';
import '../auth/auth_controller.dart';
import '../wallet/wallet_screen.dart';
import '../profile/profile_screen.dart';
import '../session/session_list_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/skill_card.dart';
import '../../widgets/user_avatar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _tabs = const [
    _DiscoverTab(),
    SessionListScreen(),
    WalletScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());

    return Scaffold(
      body: _tabs[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Discover'),
          BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_today),
              label: 'Sessions'),
          BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet_outlined),
              activeIcon: Icon(Icons.account_balance_wallet),
              label: 'Wallet'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profile'),
        ],
      ),
    );
  }
}

class _DiscoverTab extends StatelessWidget {
  const _DiscoverTab();

  @override
  Widget build(BuildContext context) {
    final ctrl = Get.find<HomeController>();
    final auth = Get.find<AuthController>();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() => Text(
                            'Hello, ${auth.currentUser.value?.name.split(' ').first ?? ''} 👋',
                            style: Theme.of(context).textTheme.titleLarge,
                          )),
                      Text('What do you want to learn today?',
                          style: Theme.of(context).textTheme.bodyMedium),
                    ],
                  ),
                ),
                Obx(() => UserAvatar(
                      url: auth.currentUser.value?.avatar ?? '',
                      name: auth.currentUser.value?.name ?? '',
                      radius: 22,
                    )),
              ],
            ),
          ),

          // Balance chip
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Obx(() {
              final user = auth.currentUser.value;
              if (user == null) return const SizedBox();
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.primary.withOpacity(0.4)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.access_time,
                        color: AppTheme.primary, size: 16),
                    const SizedBox(width: 6),
                    Text(
                      '${user.balanceHours}h available',
                      style: const TextStyle(
                          color: AppTheme.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: TextField(
              onChanged: ctrl.onSearch,
              style: const TextStyle(color: AppTheme.textLight),
              decoration: const InputDecoration(
                hintText: 'Search skills (Python, Design, English...)',
                prefixIcon: Icon(Icons.search, color: AppTheme.textMuted),
              ),
            ),
          ),

          // Categories
          Obx(() {
            if (ctrl.categories.isEmpty) return const SizedBox(height: 8);
            return SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _CategoryChip(
                    label: 'All',
                    selected: ctrl.selectedCategory.value == null,
                    onTap: () => ctrl.onCategorySelected(null),
                  ),
                  ...ctrl.categories.map((c) => _CategoryChip(
                        label: c,
                        selected: ctrl.selectedCategory.value == c,
                        onTap: () => ctrl.onCategorySelected(c),
                      )),
                ],
              ),
            );
          }),

          // Skill cards
          Expanded(
            child: Obx(() {
              if (ctrl.isLoading.value) {
                return const Center(
                    child: CircularProgressIndicator(color: AppTheme.primary));
              }
              if (ctrl.skillCards.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.search_off,
                          color: AppTheme.textMuted, size: 48),
                      const SizedBox(height: 12),
                      Text('No skills found',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(color: AppTheme.textMuted)),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () => ctrl.loadSkills(
                    q: ctrl.searchQuery.value,
                    category: ctrl.selectedCategory.value),
                color: AppTheme.primary,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                  itemCount: ctrl.skillCards.length,
                  itemBuilder: (_, i) => SkillCard(
                      data: ctrl.skillCards[i]), // ✅ Passes TeacherCard
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppTheme.dark : AppTheme.textLight,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
