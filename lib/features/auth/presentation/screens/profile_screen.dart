import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../../../core/widgets/cx_button.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        final user = state is AuthAuthenticated ? state.user : null;
        return Scaffold(
          backgroundColor: AppColors.background,
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                backgroundColor: AppColors.background,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF0A1628), Color(0xFF0A0D14)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 20),
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.success.withOpacity(0.3),
                                  blurRadius: 20,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                user?.name.isNotEmpty == true
                                    ? user!.name[0].toUpperCase()
                                    : 'B',
                                style: const TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 32,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            user?.name ?? 'Broker User',
                            style: const TextStyle(
                              fontFamily: 'Outfit', fontSize: 18, fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            user?.companyName ?? '',
                            style: const TextStyle(
                              fontFamily: 'Outfit', fontSize: 13, color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                title: const Text('Profile'),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Reputation
                    GradientCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Reputation Score',
                              style: TextStyle(fontFamily: 'Outfit', fontSize: 13,
                                  color: AppColors.textSecondary)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.star_rounded, color: AppColors.warning, size: 28),
                              const SizedBox(width: 8),
                              Text(
                                '${user?.reputationScore.toStringAsFixed(1) ?? "—"} / 5.0',
                                style: const TextStyle(
                                  fontFamily: 'Outfit', fontSize: 24, fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: (user?.isVerified == true ? AppColors.success : AppColors.warning)
                                      .withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  user?.isVerified == true ? '✓ Verified' : 'Pending',
                                  style: TextStyle(
                                    fontFamily: 'Outfit', fontSize: 12, fontWeight: FontWeight.w600,
                                    color: user?.isVerified == true ? AppColors.success : AppColors.warning,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _section('Account', [
                      _tile(Icons.email_outlined, 'Email', user?.email ?? '—'),
                      _tile(Icons.phone_outlined, 'Phone', user?.phone ?? '—'),
                      _tile(Icons.business_outlined, 'Company', user?.companyName ?? '—'),
                      _tile(Icons.badge_outlined, 'Role', 'Certified Broker'),
                    ]),
                    const SizedBox(height: 16),
                    _section('Platform', [
                      _tile(Icons.notifications_outlined, 'Notifications', 'Enabled'),
                      _tile(Icons.language_outlined, 'Language', 'English'),
                      _tile(Icons.security_outlined, 'Two-Factor Auth', 'Active'),
                    ]),
                    const SizedBox(height: 16),
                    CxButton(
                      label: 'Sign Out',
                      isOutlined: true,
                      icon: Icons.logout_rounded,
                      color: AppColors.error,
                      onPressed: () {
                        context.read<AuthBloc>().add(AuthLogoutRequested());
                        context.go('/login');
                      },
                    ),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _section(String title, List<Widget> children) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: const TextStyle(
                fontFamily: 'Outfit', fontSize: 11, fontWeight: FontWeight.w600,
                color: AppColors.textMuted, letterSpacing: 1,
              ),
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(children: children),
          ),
        ],
      );

  Widget _tile(IconData icon, String label, String value) => ListTile(
        leading: Icon(icon, color: AppColors.textSecondary, size: 20),
        title: Text(label,
            style: const TextStyle(fontFamily: 'Outfit', color: AppColors.textSecondary, fontSize: 14)),
        trailing: Text(value,
            style: const TextStyle(fontFamily: 'Outfit', color: AppColors.textPrimary,
                fontSize: 14, fontWeight: FontWeight.w500)),
      );
}
