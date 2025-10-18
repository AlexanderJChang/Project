import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:simpleprojectone/pages/welcome.dart';
import 'package:simpleprojectone/utilities/services/navigation.dart';
import 'package:simpleprojectone/utilities/services/notification_service.dart';
import 'package:simpleprojectone/utilities/services/theme_service.dart';
import 'package:timezone/data/latest.dart' as tz;

class SettingsPage extends StatefulWidget {
  final Function(ThemeMode) onThemeChanged;
  final ThemeMode currentTheme;

  const SettingsPage({
    super.key,
    required this.onThemeChanged,
    required this.currentTheme,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _isLoading = false;
  String _themePreference = 'system'; // Use string for theme preference

  @override
  void initState() {
    super.initState();
    _loadUserPreferences();
  }

  Future<void> _loadUserPreferences() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (doc.exists) {
          setState(() {
            _notificationsEnabled = doc.data()?['notificationsEnabled'] ?? true;
            _themePreference = doc.data()?['themePreference'] ?? 'system';
          });
        }
      }
    } catch (e) {
      print('Error loading preferences: $e');
    }
  }

  Future<void> _updateNotificationPreference(bool value) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'notificationsEnabled': value,
          'lastUpdated': FieldValue.serverTimestamp(),
        });

        if (value) {
          tz.initializeTimeZones();
          final bool hasPermission = await requestNotificationPermissions();

          if (hasPermission) {
            await scheduleDailyReminderNotification(
              id: 1,
              title: 'Time to learn!',
              body: 'Don\'t forget to complete your daily lessons.',
              hour: 9,
              minute: 0,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Notifications enabled'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            );
          } else {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .update({
              'notificationsEnabled': false,
            });

            setState(() {
              _notificationsEnabled = false;
            });

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Notification permission denied'),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                backgroundColor: Theme.of(context).colorScheme.errorContainer,
              ),
            );
          }
        } else {
          await cancelAllNotifications();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Notifications disabled'),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
          );
        }
      }
    } catch (e) {
      print('Error updating notification preference: $e');
      setState(() {
        _notificationsEnabled = !value;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _updateThemePreference(String value) async {
    setState(() {
      _themePreference = value;
    });

    ThemeMode newThemeMode;
    switch (value) {
      case 'light':
        newThemeMode = ThemeMode.light;
        break;
      case 'dark':
        newThemeMode = ThemeMode.dark;
        break;
      case 'system':
      default:
        newThemeMode = ThemeMode.system;
    }

    widget.onThemeChanged(newThemeMode);

    await _saveThemePreference(value);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .update({
          'themePreference': value,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error updating theme preference: $e');
    }
  }

  Future<void> _saveThemePreference(String value) async {
    bool isDarkMode;
    switch (value) {
      case 'dark':
        isDarkMode = true;
        break;
      case 'light':
        isDarkMode = false;
        break;
      case 'system':
      default:
        final brightness = MediaQuery.of(context).platformBrightness;
        isDarkMode = brightness == Brightness.dark;
    }

    await ThemeService.saveThemeMode(isDarkMode);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Settings',
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).textTheme.bodyLarge!.color),
          onPressed: () => NavigationService.goBack(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Theme.of(context).cardColor,
            child: Column(
              children: [
                SwitchListTile(
                  title: Text(
                    'Enable Notifications',
                    style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  value: _notificationsEnabled,
                  onChanged: _updateNotificationPreference,
                ),
                ListTile(
                  title: Text(
                    'Theme',
                    style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  trailing: DropdownButton<String>(
                    value: _themePreference,
                    items: const [
                      DropdownMenuItem(
                        value: 'system',
                        child: Text('System Default'),
                      ),
                      DropdownMenuItem(
                        value: 'light',
                        child: Text('Light'),
                      ),
                      DropdownMenuItem(
                        value: 'dark',
                        child: Text('Dark'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _updateThemePreference(value);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: Theme.of(context).cardColor,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.person,
                      color: Theme.of(context).textTheme.bodyLarge!.color),
                  title: Text(
                    'Account Settings',
                    style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  onTap: () {
                    // Navigate to account settings
                  },
                ),
                ListTile(
                  leading: Icon(Icons.help,
                      color: Theme.of(context).textTheme.bodyLarge!.color),
                  title: Text(
                    'Help & Support',
                    style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  onTap: () {
                    // Navigate to help & support
                  },
                ),
                ListTile(
                  leading: Icon(Icons.info,
                      color: Theme.of(context).textTheme.bodyLarge!.color),
                  title: Text(
                    'About',
                    style: TextStyle(color: Theme.of(context).textTheme.bodyLarge!.color),
                  ),
                  onTap: () {
                    // Navigate to about page
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            color: Theme.of(context).cardColor,
            child: ListTile(
              leading: Icon(Icons.exit_to_app,
                  color: Theme.of(context).colorScheme.error),
              title: Text(
                'Sign Out',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              onTap: _signOut,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      NavigationService.navigateToReplacement(context, const WelcomeScreen());
    } catch (e) {
      print('Error signing out: $e');
    }
  }
}