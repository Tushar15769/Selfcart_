import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final homeStateProvider = Provider<HomeState>((ref) {
  return HomeState(
    balance: '20,710.00',
    username: 'Jordan Silva',
    handle: '@jordans',
    stats: const [
      StatData(icon: Icons.show_chart, value: '70%', label: 'Win/Lose'),
      StatData(icon: Icons.emoji_events, value: '8', label: 'Level'),
      StatData(icon: Icons.calendar_today, value: '76', label: 'Days'),
    ],
    weekDays: [
      DayData(day: 'Mon', date: '11', active: false),
      DayData(day: 'Tue', date: '12', active: false),
      DayData(day: 'Wed', date: '13', active: true, hasActivity: true),
      DayData(day: 'Thu', date: '14', active: false, hasActivity: true),
      DayData(day: 'Fri', date: '15', active: false),
      DayData(day: 'Sat', date: '16', active: false, hasActivity: true),
      DayData(day: 'Sun', date: '17', active: false),
    ],
    friendsOnline: 12,
    streakDays: 35,
    progressDots: const [
      ProgressDot.filled,
      ProgressDot.filled,
      ProgressDot.filled,
      ProgressDot.check,
      ProgressDot.empty,
      ProgressDot.empty,
    ],
  );
});

class HomeState {
  HomeState({
    required this.balance,
    required this.username,
    required this.handle,
    required this.stats,
    required this.weekDays,
    required this.friendsOnline,
    required this.streakDays,
    required this.progressDots,
  });

  final String balance;
  final String username;
  final String handle;
  final List<StatData> stats;
  final List<DayData> weekDays;
  final int friendsOnline;
  final int streakDays;
  final List<ProgressDot> progressDots;
}

class StatData {
  const StatData({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;
}

class DayData {
  const DayData({
    required this.day,
    required this.date,
    this.active = false,
    this.hasActivity = false,
  });

  final String day;
  final String date;
  final bool active;
  final bool hasActivity;
}

enum ProgressDot { filled, check, empty }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int selectedIndex = 3;

  @override
  Widget build(BuildContext context) {
    final homeState = ref.watch(homeStateProvider);
    final accentGreen = const Color(0xFF69FF5F);
    final surface = const Color(0xFF121212);
    final surfaceDark = const Color(0xFF111111);
    final textGray = const Color(0xFF8B8B93);

    return Scaffold(
      backgroundColor: const Color(0xFF050505),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTopBar(accentGreen, surfaceDark),
                    const SizedBox(height: 24),
                    _buildProfileHeader(homeState, accentGreen, textGray),
                    const SizedBox(height: 28),
                    _buildStatsRow(homeState, accentGreen, surface, textGray),
                    const SizedBox(height: 26),
                    _buildWeekStrip(homeState, accentGreen, surfaceDark, textGray),
                    const SizedBox(height: 26),
                    _buildFeatureCards(homeState, accentGreen, surface, textGray),
                    const SizedBox(height: 24),
                    _buildBannerCard(accentGreen, surfaceDark, textGray),
                  ],
                ),
              ),
            ),
            _buildBottomNavigation(accentGreen, surfaceDark, textGray),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(Color accentGreen, Color surfaceDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => context.go('/login'),
              child: _buildIconCircle(Icons.arrow_back, surfaceDark),
            ),
            const SizedBox(width: 12),
            _buildIconCircle(Icons.settings, surfaceDark),
            const SizedBox(width: 12),
            Stack(
              children: [
                _buildIconCircle(Icons.notifications_none, surfaceDark),
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: accentGreen,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.black, width: 1.5),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        _buildBalancePill(accentGreen, surfaceDark),
      ],
    );
  }

  Widget _buildIconCircle(IconData icon, Color backgroundColor) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: backgroundColor.withOpacity(0.82),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _buildBalancePill(Color accentGreen, Color backgroundColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: backgroundColor.withOpacity(0.95),
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.06),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.currency_bitcoin, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          const Text(
            '20,710.00',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: accentGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.add, size: 18, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(HomeState state, Color accentGreen, Color textGray) {
    return Column(
      children: [
        _DashedAvatar(accentGreen: accentGreen),
        const SizedBox(height: 16),
        Text(
          state.username,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          state.handle,
          style: TextStyle(
            color: textGray,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(HomeState state, Color accentGreen, Color surface, Color textGray) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          ...List.generate(state.stats.length, (index) {
            final stat = state.stats[index];
            return Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (index > 0)
                    Container(
                      width: 1,
                      height: 48,
                      color: Colors.white.withOpacity(0.12),
                      margin: const EdgeInsets.only(right: 16),
                    ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(stat.icon, color: accentGreen, size: 20),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        stat.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        stat.label,
                        style: TextStyle(
                          color: textGray,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          })
        ],
      ),
    );
  }

  Widget _buildWeekStrip(HomeState state, Color accentGreen, Color backgroundColor, Color textGray) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: state.weekDays.map((day) {
          return Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: day.active ? Colors.white.withOpacity(0.06) : Colors.transparent,
                borderRadius: BorderRadius.circular(18),
                border: day.active ? Border.all(color: accentGreen, width: 1.5) : null,
              ),
              child: Column(
                children: [
                  if (day.hasActivity)
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: day.active ? accentGreen : Colors.white,
                        shape: BoxShape.circle,
                      ),
                    )
                  else
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: textGray,
                        shape: BoxShape.circle,
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    day.day,
                    style: TextStyle(
                      color: day.active ? Colors.white : textGray,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    day.date,
                    style: TextStyle(
                      color: day.active ? Colors.white : textGray,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFeatureCards(HomeState state, Color accentGreen, Color backgroundColor, Color textGray) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildFriendsCard(state, accentGreen, backgroundColor, textGray)),
            const SizedBox(width: 16),
            Expanded(child: _buildStreakCard(state, accentGreen, backgroundColor, textGray)),
          ],
        ),
      ],
    );
  }

  Widget _buildFriendsCard(HomeState state, Color accentGreen, Color backgroundColor, Color textGray) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 50,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(left: 0, child: _buildFriendAvatar(0)),
                Positioned(left: 22, child: _buildFriendAvatar(1)),
                Positioned(left: 44, child: _buildFriendAvatar(2)),
                Positioned(left: 66, child: _buildFriendAvatar(3)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Friends',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${state.friendsOnline} online',
            style: TextStyle(
              color: accentGreen,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFriendAvatar(int index) {
    final colors = [
      Color(0xFF7CFF9A),
      Color(0xFF5CE1FF),
      Color(0xFFFA7FFF),
      Color(0xFF00D895),
    ];

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: colors[index % colors.length],
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF0A0A0A), width: 3),
      ),
      child: Center(
        child: Text(
          String.fromCharCode(65 + index),
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildStreakCard(HomeState state, Color accentGreen, Color backgroundColor, Color textGray) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Keep it up!',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '35 days in a row you are here!',
                  style: TextStyle(
                    color: textGray,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: state.progressDots.map((dot) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildProgressDot(dot, accentGreen),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [accentGreen.withOpacity(0.35), Colors.transparent],
                radius: 0.9,
                center: Alignment.center,
              ),
            ),
            child: const Center(
              child: Icon(Icons.emoji_events, color: Colors.white, size: 34),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressDot(ProgressDot dot, Color accentGreen) {
    switch (dot) {
      case ProgressDot.filled:
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: accentGreen,
            shape: BoxShape.circle,
          ),
        );
      case ProgressDot.check:
        return Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: accentGreen,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, size: 12, color: Colors.black),
        );
      case ProgressDot.empty:
      default:
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
        );
    }
  }

  Widget _buildBannerCard(Color accentGreen, Color backgroundColor, Color textGray) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: accentGreen.withOpacity(0.16),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Icon(
                Icons.double_arrow,
                color: accentGreen,
                size: 32,
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Complete new tasks',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Finish your goals and unlock the next streak bonus by completing new tasks today.',
                  style: TextStyle(
                    color: textGray,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigation(Color accentGreen, Color backgroundColor, Color textGray) {
    final tabs = [
      _BottomTab(icon: Icons.grid_view, label: 'Main'),
      _BottomTab(icon: Icons.language, label: 'News'),
      _BottomTab(icon: Icons.shopping_bag, label: 'Shop'),
      _BottomTab(icon: Icons.person, label: 'Profile'),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF080808),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.04), width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: tabs.asMap().entries.map((entry) {
          final index = entry.key;
          final tab = entry.value;
          final active = selectedIndex == index;
          return GestureDetector(
            onTap: () => setState(() => selectedIndex = index),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (active)
                  Container(
                    width: 24,
                    height: 3,
                    decoration: BoxDecoration(
                      color: accentGreen,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  )
                else
                  const SizedBox(height: 3),
                const SizedBox(height: 8),
                Icon(tab.icon, color: active ? accentGreen : textGray, size: 22),
                const SizedBox(height: 6),
                Text(
                  tab.label,
                  style: TextStyle(
                    color: active ? accentGreen : textGray,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _BottomTab {
  const _BottomTab({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

class _DashedAvatar extends StatelessWidget {
  const _DashedAvatar({required this.accentGreen});

  final Color accentGreen;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedCirclePainter(accentGreen),
      child: Container(
        width: 120,
        height: 120,
        alignment: Alignment.center,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF1F1F1F),
            border: Border.all(color: const Color(0xFFFFFFFF), width: 1.5),
          ),
          child: const Center(
            child: Text(
              'JS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter(this.accentGreen);

  final Color accentGreen;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = accentGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final radius = size.width / 2 - 4;
    final circumference = 2 * 3.141592653589793 * radius;
    const dashWidth = 6.0;
    const gapWidth = 6.0;
    var start = 0.0;

    while (start < circumference) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset(size.width / 2, size.height / 2), radius: radius),
        start / radius,
        dashWidth / radius,
        false,
        paint,
      );
      start += dashWidth + gapWidth;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
