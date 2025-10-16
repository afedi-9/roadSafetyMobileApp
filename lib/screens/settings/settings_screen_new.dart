import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:myfirst_app/theme/theme_manager.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _locationEnabled = true;
  bool _darkMode = false;
  String _appVersion = '1.0.0';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAppInfo();
    _loadPreferences();
  }

  Future<void> _loadAppInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      setState(() {
        _appVersion = 'v${packageInfo.version} (${packageInfo.buildNumber})';
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _loadPreferences() {
    final themeManager = Provider.of<ThemeManager>(context, listen: false);
    setState(() {
      _darkMode = themeManager.themeMode == ThemeMode.dark;
    });
  }

  void _toggleDarkMode(bool value) {
    setState(() => _darkMode = value);
    final themeManager = Provider.of<ThemeManager>(context, listen: false);
    themeManager.toggleTheme();
  }

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not launch URL')),
      );
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Logout'),
          content: const Text('Are you sure you want to logout?'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Logout', style: TextStyle(color: Colors.red)),
              onPressed: () {
                // TODO: Implement logout
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Close settings
                // Navigate to login screen
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // Account Settings
                _buildSectionHeader('ACCOUNT'),
                _buildListTile(
                  context,
                  Icons.person_outline,
                  'Edit Profile',
                  onTap: () {
                    Navigator.pushNamed(context, '/profile');
                  },
                ),
                _buildListTile(
                  context,
                  Icons.password_outlined,
                  'Change Password',
                  onTap: () {
                    // TODO: Navigate to change password screen
                  },
                ),
                _buildListTile(
                  context,
                  Icons.notifications_active_outlined,
                  'Notifications',
                  trailing: Switch(
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                      // TODO: Save notification preference
                    },
                    activeColor: Theme.of(context).primaryColor,
                  ),
                ),
                _buildListTile(
                  context,
                  Icons.location_on_outlined,
                  'Location Services',
                  trailing: Switch(
                    value: _locationEnabled,
                    onChanged: (value) {
                      setState(() => _locationEnabled = value);
                      // TODO: Toggle location services
                    },
                    activeColor: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(height: 8),
                
                // App Settings
                _buildSectionHeader('APP SETTINGS'),
                _buildListTile(
                  context,
                  Icons.dark_mode_outlined,
                  'Dark Mode',
                  trailing: Switch(
                    value: _darkMode,
                    onChanged: _toggleDarkMode,
                    activeColor: Theme.of(context).primaryColor,
                  ),
                ),
                _buildListTile(
                  context,
                  Icons.language_outlined,
                  'Language',
                  subtitle: 'English',
                  onTap: () {
                    // TODO: Show language selection
                  },
                ),
                _buildListTile(
                  context,
                  Icons.speed_outlined,
                  'Units',
                  subtitle: 'Metric (km/h)',
                  onTap: () {
                    // TODO: Show units selection
                  },
                ),
                const SizedBox(height: 8),
                
                // Support
                _buildSectionHeader('SUPPORT'),
                _buildListTile(
                  context,
                  Icons.help_outline,
                  'Help Center',
                  onTap: () {
                    Navigator.pushNamed(context, '/help');
                  },
                ),
                _buildListTile(
                  context,
                  Icons.article_outlined,
                  'Terms of Service',
                  onTap: () => _launchURL('https://example.com/terms'),
                ),
                _buildListTile(
                  context,
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  onTap: () => _launchURL('https://example.com/privacy'),
                ),
                _buildListTile(
                  context,
                  Icons.mail_outline,
                  'Contact Support',
                  onTap: () => _launchURL('mailto:support@example.com'),
                ),
                _buildListTile(
                  context,
                  Icons.star_border,
                  'Rate Us',
                  onTap: () {
                    // TODO: Open app store for rating
                  },
                ),
                const SizedBox(height: 8),
                
                // About
                _buildSectionHeader('ABOUT'),
                _buildListTile(
                  context,
                  Icons.info_outline,
                  'About App',
                  subtitle: 'Drive Safe Ghana',
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Drive Safe Ghana',
                      applicationVersion: _appVersion,
                      applicationIcon: const FlutterLogo(size: 50),
                      children: [
                        const SizedBox(height: 16),
                        const Text(
                          'A road safety app designed to help Ghanaian drivers stay safe on the road.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        const Text('© 2023 Drive Safe Ghana. All rights reserved.'),
                      ],
                    );
                  },
                ),
                _buildListTile(
                  context,
                  Icons.update_outlined,
                  'Check for Updates',
                  subtitle: 'Latest version',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('You are using the latest version')),
                    );
                  },
                ),
                const SizedBox(height: 16),
                
                // Logout Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ElevatedButton.icon(
                    onPressed: _showLogoutDialog,
                    icon: const Icon(Icons.logout, size: 20),
                    label: const Text('Logout'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[50],
                      foregroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                
                // App Version
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Text(
                    'Version $_appVersion',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildListTile(
    BuildContext context, 
    IconData icon,
    String title, {
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).primaryColor),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        subtitle: subtitle != null ? Text(subtitle) : null,
        trailing: trailing ?? const Icon(Icons.chevron_right, size: 20),
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
