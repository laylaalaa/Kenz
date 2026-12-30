import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_cubit.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_state.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _formatBirthDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '';
    try {
      final date = DateTime.parse(rawDate);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return rawDate;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: GlassAppBar(
        title: Text(
          AppLocalizations.of(context)!.my_profile,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final authCubit = context.read<AuthCubit>();
          final user = authCubit.userData;

          String firstName = '';
          String lastName = '';
          if (user['name'] is Map) {
            firstName = user['name']['firstname'] ?? '';
            lastName = user['name']['lastname'] ?? '';
          } else if (user['name'] != null) {
            final names = user['name'].toString().split(' ');
            firstName = names.isNotEmpty ? names[0] : '';
            lastName = names.length > 1 ? names.sublist(1).join(' ') : '';
          }

          final displayName = '$firstName $lastName'.trim().isEmpty
              ? (user['username'] ?? AppLocalizations.of(context)!.guest_user)
              : '$firstName $lastName'.trim();

          final username = user['username'] != null && user['username'].toString().isNotEmpty
              ? '@${user['username']}'
              : '';

          final email = user['email'] ?? '';
          final phone = user['phone'] != null && user['phone'].toString().isNotEmpty
              ? '${user['countryCode'] ?? ''} ${user['phone']}'.trim()
              : '';
          final location = authCubit.location ?? user['location'] ?? '';
          final birthDate = _formatBirthDate(user['birthDate']?.toString());
          final gender = user['gender'] ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // User Header Card
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassSurface(
                    borderRadius: BorderRadius.circular(20),
                    blurIntensity: 16,
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        UserAvatar(
                          size: 90,
                          imagePath: authCubit.profileImagePath ?? user['imagePath'],
                          avatarIndex: authCubit.avatarIndex ?? user['avatarIndex'] as int?,
                          borderColor: const Color(0xff4E0189),
                          borderWidth: 3,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          displayName,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),
                        if (username.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            username,
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark ? const Color(0xffC084FC) : const Color(0xff4E0189),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (email.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, '/edit_profile');
                            },
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text(
                              'Edit Data',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff4E0189),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // User Info Details List
                _buildInfoTile(
                  context,
                  icon: Icons.person_outline,
                  title: '${AppLocalizations.of(context)!.first_name} & ${AppLocalizations.of(context)!.last_name}',
                  value: displayName,
                  isDark: isDark,
                ),
                _buildInfoTile(
                  context,
                  icon: Icons.alternate_email,
                  title: 'Username',
                  value: username,
                  isDark: isDark,
                ),
                _buildInfoTile(
                  context,
                  icon: Icons.email_outlined,
                  title: AppLocalizations.of(context)!.email,
                  value: email,
                  isDark: isDark,
                ),
                _buildInfoTile(
                  context,
                  icon: Icons.phone_outlined,
                  title: AppLocalizations.of(context)!.phone_number,
                  value: phone,
                  isDark: isDark,
                ),
                _buildInfoTile(
                  context,
                  icon: Icons.location_on_outlined,
                  title: AppLocalizations.of(context)!.location,
                  value: location,
                  isDark: isDark,
                ),
                _buildInfoTile(
                  context,
                  icon: Icons.cake_outlined,
                  title: AppLocalizations.of(context)!.date_of_birth,
                  value: birthDate,
                  isDark: isDark,
                ),
                _buildInfoTile(
                  context,
                  icon: Icons.wc_outlined,
                  title: AppLocalizations.of(context)!.gender,
                  value: gender,
                  isDark: isDark,
                ),

                const SizedBox(height: 20),

                // Logout Action
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: GlassSurface(
                    borderRadius: BorderRadius.circular(16),
                    blurIntensity: 12,
                    elevated: false,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.logout, size: 20, color: Colors.red),
                      ),
                      title: Text(
                        AppLocalizations.of(context)!.log_out,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                      onTap: () {
                        context.read<AuthCubit>().logout();
                        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
                      },
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required bool isDark,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: GlassSurface(
        borderRadius: BorderRadius.circular(16),
        blurIntensity: 12,
        elevated: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xff4E0189).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: isDark ? const Color(0xffC084FC) : const Color(0xff4E0189),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value.isNotEmpty ? value : AppLocalizations.of(context)!.not_set,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
