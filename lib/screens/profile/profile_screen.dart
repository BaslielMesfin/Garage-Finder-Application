import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/profile_info_card.dart';
import 'edit_profile_screen.dart';

/// Profile screen showing user info
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.appUser;
    final firebaseUser = authProvider.firebaseUser;

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Title
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Profile',
                  style: AppTextStyles.heading3.copyWith(
                    color: AppColors.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Profile Picture
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.backgroundGray,
                  border: Border.all(color: AppColors.primaryBlue, width: 3),
                  image: user?.photoUrl != null
                      ? DecorationImage(
                          image: NetworkImage(user!.photoUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: user?.photoUrl == null
                    ? const Icon(
                        Icons.person,
                        size: 50,
                        color: AppColors.textLight,
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              // Name
              Text(
                user?.name ?? firebaseUser?.displayName ?? 'User',
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 4),
              // Member Since
              Text(
                user?.memberSinceYear ?? 'Member since ${DateTime.now().year}',
                style: AppTextStyles.subtitle,
              ),
              const SizedBox(height: 32),
              // Email Card
              ProfileInfoCard(
                icon: Icons.email_outlined,
                label: 'Email',
                value: user?.email ?? firebaseUser?.email ?? 'No email',
              ),
              const SizedBox(height: 12),
              // Phone Card
              ProfileInfoCard(
                icon: Icons.phone_outlined,
                label: 'Phone',
                value: user?.phone ?? 'Not set',
              ),
              const SizedBox(height: 12),
              // Location Card
              ProfileInfoCard(
                icon: Icons.location_on_outlined,
                label: 'Location',
                value: user?.location ?? 'Not set',
              ),
              const SizedBox(height: 32),
              // Edit Profile Button
              OutlinedPrimaryButton(
                text: 'Edit Profile',
                icon: Icons.edit_outlined,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              // Logout Button
              OutlinedPrimaryButton(
                text: 'Logout',
                icon: Icons.logout,
                borderColor: AppColors.favoriteRed,
                textColor: AppColors.favoriteRed,
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Logout'),
                      content: const Text('Are you sure you want to logout?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text(
                            'Logout',
                            style: TextStyle(color: AppColors.favoriteRed),
                          ),
                        ),
                      ],
                    ),
                  );

                  if (confirmed == true) {
                    await authProvider.signOut();
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
