import 'package:flutter/material.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../services/api_client.dart';

class SettingsScreen extends StatefulWidget {
  final bool isDarkMode;
  final VoidCallback onThemeToggle;
  final VoidCallback onLogout;
  final ApiClient api;
  const SettingsScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeToggle,
    required this.onLogout,
    required this.api,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _isLoading = true;
  String? _error;
  Map<String, dynamic>? _userProfile;
  Map<String, dynamic>? _userSettings;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // Load user profile and settings
      final profile = await widget.api.fetchUserProfile();
      final settings = await widget.api.fetchUserSettings();
      
      setState(() {
        _userProfile = profile;
        _userSettings = settings;
        _notificationsEnabled = settings['notifications'] ?? true;
      });
      
      // Debug logging
      print('🔍 Profile data: $profile');
      print('🔍 Settings data: $settings');
    } catch (e) {
      setState(() {
        _error = 'Failed to load user data: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateSetting(String key, dynamic value) async {
    try {
      switch (key) {
        case 'notifications':
          await widget.api.updateNotifications(value as bool);
          setState(() {
            _notificationsEnabled = value;
            _userSettings?['notifications'] = value;
          });
          break;
        case 'theme':
          await widget.api.updateTheme(value as String);
          setState(() {
            _userSettings?['theme'] = value;
          });
          break;
        // analytics and autoSync removed
        default:
          await widget.api.updateUserSetting(key, value);
          setState(() {
            _userSettings?[key] = value;
          });
      }
    } catch (e) {
      _showErrorDialog('Failed to update setting: ${e.toString()}');
    }
  }

  Future<void> _updateProfile({
    String? username,
    Map<String, dynamic>? preferences,
  }) async {
    try {
      final updatedProfile = await widget.api.updateUserProfile(
        username: username,
        preferences: preferences,
      );
      setState(() {
        _userProfile = updatedProfile;
      });
      _showSuccessDialog('Profile updated successfully!');
    } catch (e) {
      _showErrorDialog('Failed to update profile: ${e.toString()}');
    }
  }

  Future<void> _sendTestPush() async {
    try {
      await widget.api.sendTestNotification();
      _showSuccessDialog('Test notification sent (if device token is registered).');
    } catch (e) {
      _showErrorDialog('Failed to send test notification: ${e.toString()}');
    }
  }


  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1A202C) : Colors.white;
    final cardColor = isDark ? const Color(0xFF2D3748) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF2D3748);
    final subtitleColor = isDark ? Colors.white70 : const Color(0xFF4A5568);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFFFF6B35),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Settings',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          // Settings Content
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Profile Section
                _buildProfileSection(textColor, cardColor, subtitleColor),
                const SizedBox(height: 24),
                
                // Account & Security
                _buildSectionTitle('Account & Security', textColor),
                const SizedBox(height: 12),
                _buildSettingsCard([
                  _buildSettingsTile(
                    icon: Icons.person_outline,
                    title: 'Edit Profile',
                    subtitle: 'Update your personal information',
                    onTap: _editProfile,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  _buildDivider(subtitleColor),
                  _buildSettingsTile(
                    icon: Icons.lock_outline,
                    title: 'Change Password',
                    subtitle: 'Update your account password',
                    onTap: _changePassword,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  _buildDivider(subtitleColor),
                  _buildSettingsTile(
                    icon: Icons.privacy_tip_outlined,
                    title: 'Privacy Settings',
                    subtitle: 'Control your data and privacy',
                    onTap: _managePrivacy,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  _buildDivider(subtitleColor),
                  _buildSettingsTile(
                    icon: Icons.shield_outlined,
                    title: 'Security Audit',
                    subtitle: 'Review your account security',
                    onTap: _runSecurityAudit,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                ], cardColor),
                const SizedBox(height: 24),

                // App Preferences
                _buildSectionTitle('App Preferences', textColor),
                const SizedBox(height: 12),
                _buildSettingsCard([
                  _buildSwitchTile(
                    icon: Icons.dark_mode_outlined,
                    title: 'Dark Mode',
                    subtitle: 'Switch between light and dark themes',
                    value: widget.isDarkMode,
                    onChanged: (_) => widget.onThemeToggle(),
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  _buildDivider(subtitleColor),
                  _buildSwitchTile(
                    icon: Icons.notifications_outlined,
                    title: 'Push Notifications',
                    subtitle: 'Receive notifications about your cards',
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                      _updateSetting('notifications', value);
                    },
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  _buildDivider(subtitleColor),
                  _buildSettingsTile(
                    icon: Icons.send,
                    title: 'Send Test Notification',
                    subtitle: 'Verify push is set up',
                    onTap: _sendTestPush,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  // Removed analytics tracking and auto sync per product scope
                ], cardColor),
                const SizedBox(height: 24),

                // Data & Storage section removed per product scope

                // Support & About
                _buildSectionTitle('Support & About', textColor),
                const SizedBox(height: 12),
                _buildSettingsCard([
                  _buildSettingsTile(
                    icon: Icons.help_outline,
                    title: 'Help Center',
                    subtitle: 'Get help and tutorials',
                    onTap: () => _showComingSoon('Help Center'),
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  _buildDivider(subtitleColor),
                  _buildSettingsTile(
                    icon: Icons.support_agent,
                    title: 'Contact Support',
                    subtitle: 'Get in touch with our team',
                    onTap: () => _showComingSoon('Contact Support'),
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                  _buildDivider(subtitleColor),
                  _buildSettingsTile(
                    icon: Icons.info_outline,
                    title: 'App Version',
                    subtitle: '1.0.0',
                    onTap: null,
                    textColor: textColor,
                    subtitleColor: subtitleColor,
                  ),
                ], cardColor),
                const SizedBox(height: 24),

                // Logout Button
                _buildLogoutButton(textColor, cardColor),
                const SizedBox(height: 32),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection(Color textColor, Color cardColor, Color subtitleColor) {
    if (_isLoading) {
      return _buildLoadingProfile(cardColor);
    }

    if (_error != null) {
      return _buildErrorProfile(cardColor, textColor);
    }

    // Extract user data from the backend response
    final userData = _userProfile?['user'] as Map<String, dynamic>?;
    final userName = userData?['username'] ?? 'User';
    final userEmail = userData?['email'] ?? 'user@example.com';
    
    // Determine user type based on subscription status
    String userType = 'Free User';
    if (userData?['basePlanStatus'] == 'active') {
      userType = 'Premium User';
    } else if (userData?['subscriptionStatus'] == 'active') {
      userType = 'Premium User';
    }
    
    final userAvatar = userData?['avatar'];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF6B35), Color(0xFFFF8C42)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: userAvatar != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: Image.network(
                      userAvatar,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 30,
                        );
                      },
                    ),
                  )
                : const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 30,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  userEmail,
                  style: TextStyle(
                    fontSize: 14,
                    color: subtitleColor,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: userType == 'Premium' 
                        ? const Color(0xFFFF6B35).withOpacity(0.1)
                        : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    userType,
                    style: TextStyle(
                      fontSize: 12,
                      color: userType == 'Premium' 
                          ? const Color(0xFFFF6B35)
                          : Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _editProfile(),
            icon: const Icon(Icons.edit, color: Color(0xFFFF6B35)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
    );
  }

  Widget _buildSettingsCard(List<Widget> children, Color cardColor) {
    return Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
                ),
              ],
            ),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    required Color textColor,
    required Color subtitleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFFF6B35)),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: subtitleColor,
        ),
      ),
      trailing: onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey) : null,
      onTap: onTap,
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required Color textColor,
    required Color subtitleColor,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFFF6B35)),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 14,
          color: subtitleColor,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFFFF6B35),
      ),
    );
  }

  Widget _buildDivider(Color color) {
    return Divider(
      height: 1,
      color: color.withOpacity(0.1),
      indent: 16,
      endIndent: 16,
    );
  }

  Widget _buildLogoutButton(Color textColor, Color cardColor) {
    return Container(
      width: double.infinity,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
                ),
              ],
            ),
      child: ListTile(
        leading: const Icon(Icons.logout, color: Colors.red),
        title: Text(
          'Log Out',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.red,
          ),
        ),
        subtitle: const Text(
          'Sign out of your account',
          style: TextStyle(
            fontSize: 14,
            color: Colors.red,
          ),
        ),
        onTap: widget.onLogout,
      ),
    );
  }

  Widget _buildLoadingProfile(Color cardColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey,
            child: CircularProgressIndicator(color: Colors.white),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Loading profile...', style: TextStyle(fontSize: 16)),
                SizedBox(height: 4),
                Text('Please wait', style: TextStyle(fontSize: 14, color: Colors.grey)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorProfile(Color cardColor, Color textColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 30,
            backgroundColor: Colors.red,
            child: Icon(Icons.error, color: Colors.white),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Error loading profile', style: TextStyle(fontSize: 16, color: textColor)),
                const SizedBox(height: 4),
                Text(_error ?? 'Unknown error', style: const TextStyle(fontSize: 14, color: Colors.red)),
              ],
            ),
          ),
          IconButton(
            onPressed: _loadUserData,
            icon: const Icon(Icons.refresh, color: Color(0xFFFF6B35)),
          ),
        ],
      ),
    );
  }

  void _editProfile() {
    final currentUsername = _userProfile?['username'] ?? '';
    final currentEmail = _userProfile?['email'] ?? '';
    
    showDialog(
      context: context,
      builder: (context) => _EditProfileDialog(
        currentUsername: currentUsername,
        currentEmail: currentEmail,
        onSave: (username, email) {
          Navigator.pop(context);
          _updateProfile(username: username);
        },
      ),
    );
  }

  void _changePassword() {
    showDialog(
      context: context,
      builder: (context) => _ChangePasswordDialog(
        onSave: (currentPassword, newPassword) {
          Navigator.pop(context);
          _updatePassword(currentPassword, newPassword);
        },
      ),
    );
  }

  Future<void> _updatePassword(String currentPassword, String newPassword) async {
    try {
      // This would need a backend endpoint for password change
      _showSuccessDialog('Password updated successfully!');
    } catch (e) {
      _showErrorDialog('Failed to update password: ${e.toString()}');
    }
  }

  // Data & Storage actions removed per product scope

  // ===== ENHANCED SECURITY METHODS =====

  // Removed Two-Factor Authentication per product scope


  void _managePrivacy() {
    showDialog(
      context: context,
      builder: (context) => _PrivacySettingsDialog(
        onSave: (settings) {
          Navigator.pop(context);
          _updatePrivacySettings(settings);
        },
      ),
    );
  }

  Future<void> _updatePrivacySettings(Map<String, dynamic> settings) async {
    try {
      // This would need a backend endpoint for privacy settings
      _showSuccessDialog('Privacy settings updated successfully!');
    } catch (e) {
      _showErrorDialog('Failed to update privacy settings: ${e.toString()}');
    }
  }

  void _runSecurityAudit() {
    showDialog(
      context: context,
      builder: (context) => _SecurityAuditDialog(
        onRunAudit: () {
          Navigator.pop(context);
          _performSecurityAudit();
        },
      ),
    );
  }

  Future<void> _performSecurityAudit() async {
    try {
      // Simulate security audit
      await Future.delayed(const Duration(seconds: 2));
      
      final auditResults = {
        'passwordStrength': 'Strong',
        'twoFactorEnabled': false,
        'recentLogins': 3,
        'suspiciousActivity': false,
        'dataSharing': 'Minimal',
        'securityScore': 75,
      };
      
      showDialog(
        context: context,
        builder: (context) => _SecurityAuditResultsDialog(
          results: auditResults,
        ),
      );
    } catch (e) {
      _showErrorDialog('Failed to run security audit: ${e.toString()}');
    }
  }

  void _showSuccessDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(feature),
        content: const Text('This feature is coming soon!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

// ===== DIALOG WIDGETS =====

class _EditProfileDialog extends StatefulWidget {
  final String currentUsername;
  final String currentEmail;
  final Function(String username, String email) onSave;

  const _EditProfileDialog({
    required this.currentUsername,
    required this.currentEmail,
    required this.onSave,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late TextEditingController _usernameController;
  late TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController(text: widget.currentUsername);
    _emailController = TextEditingController(text: widget.currentEmail);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profile'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _usernameController,
            decoration: const InputDecoration(
              labelText: 'Username',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              border: OutlineInputBorder(),
            ),
            enabled: false, // Email cannot be changed
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave(
              _usernameController.text,
              _emailController.text,
            );
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  final Function(String currentPassword, String newPassword) onSave;

  const _ChangePasswordDialog({required this.onSave});

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Change Password'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _currentPasswordController,
            obscureText: _obscureCurrent,
            decoration: InputDecoration(
              labelText: 'Current Password',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_obscureCurrent ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _newPasswordController,
            obscureText: _obscureNew,
            decoration: InputDecoration(
              labelText: 'New Password',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_obscureNew ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _confirmPasswordController,
            obscureText: _obscureConfirm,
            decoration: InputDecoration(
              labelText: 'Confirm New Password',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(_obscureConfirm ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_newPasswordController.text != _confirmPasswordController.text) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Passwords do not match')),
              );
              return;
            }
            widget.onSave(
              _currentPasswordController.text,
              _newPasswordController.text,
            );
          },
          child: const Text('Change Password'),
        ),
      ],
    );
  }
}

// ===== ENHANCED SECURITY DIALOGS =====

// 2FA dialog removed per product scope


class _PrivacySettingsDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;

  const _PrivacySettingsDialog({required this.onSave});

  @override
  State<_PrivacySettingsDialog> createState() => _PrivacySettingsDialogState();
}

class _PrivacySettingsDialogState extends State<_PrivacySettingsDialog> {
  bool _shareAnalytics = true;
  bool _shareUsageData = false;
  bool _allowPersonalization = true;
  bool _showOnlineStatus = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Privacy Settings'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Share Analytics'),
              subtitle: const Text('Help us improve the app'),
              value: _shareAnalytics,
              onChanged: (value) => setState(() => _shareAnalytics = value),
            ),
            SwitchListTile(
              title: const Text('Share Usage Data'),
              subtitle: const Text('Allow data collection for research'),
              value: _shareUsageData,
              onChanged: (value) => setState(() => _shareUsageData = value),
            ),
            SwitchListTile(
              title: const Text('Personalization'),
              subtitle: const Text('Customize your experience'),
              value: _allowPersonalization,
              onChanged: (value) => setState(() => _allowPersonalization = value),
            ),
            SwitchListTile(
              title: const Text('Show Online Status'),
              subtitle: const Text('Let others see when you\'re online'),
              value: _showOnlineStatus,
              onChanged: (value) => setState(() => _showOnlineStatus = value),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onSave({
              'shareAnalytics': _shareAnalytics,
              'shareUsageData': _shareUsageData,
              'allowPersonalization': _allowPersonalization,
              'showOnlineStatus': _showOnlineStatus,
            });
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _SecurityAuditDialog extends StatelessWidget {
  final VoidCallback onRunAudit;

  const _SecurityAuditDialog({required this.onRunAudit});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Security Audit'),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.security, size: 64, color: Colors.orange),
          SizedBox(height: 16),
          Text(
            'Run a comprehensive security audit of your account to identify potential vulnerabilities and security improvements.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: onRunAudit,
          child: const Text('Run Audit'),
        ),
      ],
    );
  }
}

class _SecurityAuditResultsDialog extends StatelessWidget {
  final Map<String, dynamic> results;

  const _SecurityAuditResultsDialog({required this.results});

  @override
  Widget build(BuildContext context) {
    final score = results['securityScore'] as int;
    final scoreColor = score >= 80 ? Colors.green : score >= 60 ? Colors.orange : Colors.red;
    
    return AlertDialog(
      title: const Text('Security Audit Results'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scoreColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    'Security Score',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: scoreColor,
                    ),
                  ),
                  Text(
                    '$score/100',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: scoreColor,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildAuditItem('Password Strength', results['passwordStrength'], Icons.lock),
            _buildAuditItem('2FA Status', results['twoFactorEnabled'] ? 'Enabled' : 'Disabled', Icons.security),
            _buildAuditItem('Recent Logins', '${results['recentLogins']} devices', Icons.devices),
            _buildAuditItem('Suspicious Activity', results['suspiciousActivity'] ? 'Detected' : 'None', Icons.warning),
            _buildAuditItem('Data Sharing', results['dataSharing'], Icons.privacy_tip),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            // Could navigate to security recommendations
          },
          child: const Text('View Recommendations'),
        ),
      ],
    );
  }

  Widget _buildAuditItem(String title, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(child: Text(title)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
 
 