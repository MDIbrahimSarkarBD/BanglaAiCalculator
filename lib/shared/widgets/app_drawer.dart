import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/routes/app_routes.dart';
import '../../core/providers/language_provider.dart';
import '../../core/providers/theme_provider.dart';

// অ্যাপ ড্রয়ার - সাইড নেভিগেশন মেনু উইজেট
class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _version = '...'; // ভার্সন লোড হওয়ার আগে দেখানো টেক্সট
  User? _user;

  @override
  void initState() {
    super.initState();
    _initPackageInfo(); // অ্যাপের ভার্সন লোড করা
    _initUser();
  }

  void _initUser() {
    _user = FirebaseAuth.instance.currentUser;
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      if (mounted) {
        setState(() {
          _user = user;
        });
      }
    });
  }

  // প্যাকেজ ইনফরমেশন ইনিশিয়ালাইজ করা
  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _version = 'v${info.version}';
    });
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context); // ভাষা প্রোভাইডার
    final bool isBangla = languageProvider.isBangla; // বাংলা ভাষা চেক

    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // ড্রয়ার হেডার - অ্যাপের নাম এবং ভার্সন
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_user?.photoURL != null)
                      CircleAvatar(
                        backgroundImage: NetworkImage(_user!.photoURL!),
                        radius: 24,
                      )
                    else
                      Image.asset(
                        'assets/icon/app_icon.png', // কাস্টম অ্যাপ আইকন
                        width: 48,
                        height: 48,
                      ),
                    const SizedBox(height: 12),
                    Text(
                      _user?.displayName ?? (isBangla ? 'বাংলা এআই ক্যালকুলেটর' : 'Bangla AI Calculator'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      _version, // ডাইনামিক ভার্সন
                      style: TextStyle(
                        color: Colors.white.withAlpha((255 * 0.8).round()),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: Image.asset(
                    'assets/icon/app_icon2.png',
                    width: 40,
                    height: 40,
                  ),
                ),
              ],
            ),
          ),
          // মূল নেভিগেশন আইটেমসমূহ
          _buildDrawerItem(
            context,
            icon: Icons.calculate,
            title: isBangla ? 'ক্যালকুলেটর' : 'Calculator',
            route: AppRoutes.calculator,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.history,
            title: isBangla ? 'হিস্টোরি' : 'History',
            route: AppRoutes.history,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.smart_toy,
            title: isBangla ? 'এআই সহায়তা' : 'AI Assistant',
            route: AppRoutes.ai,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.stream,
            title: isBangla ? 'স্ট্রিমিং ডেমো' : 'Streaming Demo',
            route: AppRoutes.streamingDemo,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.checklist,
            title: isBangla ? 'টু-ডু লিস্ট' : 'To-Do List',
          ), // <-- FIX applied here
          _buildDrawerItem(
            context,
            icon: Icons.storage,
            title: isBangla ? 'ব্যাকআপ কেন্দ্র' : 'Backup Center',
            route: AppRoutes.backup,
          ),
          const Divider(),
          // ব্যবহারকারী সংক্রান্ত আইটেমসমূহ
          _buildDrawerItem(
            context,
            icon: Icons.person,
            title: isBangla ? 'প্রোফাইল' : 'Profile',
            route: AppRoutes.profile,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.login,
            title: isBangla ? 'লগইন' : 'Login',
            route: AppRoutes.login,
          ),
          _buildDrawerItem(
            context,
            icon: Icons.app_registration,
            title: isBangla ? 'সাইন আপ' : 'Sign Up',
            route: AppRoutes.signup,
          ),
          const Divider(),
          // সেটিংস এবং অন্যান্য আইটেমসমূহ
          _buildDrawerItem(
            context,
            icon: Icons.language,
            title: isBangla ? 'ভাষা পরিবর্তন করুন' : 'Change Language',
            onTap: () {
              languageProvider.toggleLanguage(); // ভাষা পরিবর্তন
              Navigator.pop(context); // ড্রয়ার বন্ধ করা
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            title: isBangla ? 'সেটিংস' : 'Settings',
            onTap: () {
              _showSettingsDialog(context); // সেটিংস ডায়ালগ দেখানো
            },
          ),
          _buildDrawerItem(
            context,
            icon: Icons.info,
            title: isBangla ? 'অ্যাপ সম্পর্কে' : 'About App',
            onTap: () {
              _showAboutDialog(context); // অ্যাবাউট ডায়ালগ দেখানো
            },
          ),
        ],
      ),
    );
  }

  // ড্রয়ার আইটেম তৈরির হেল্পার মেথড
  Widget _buildDrawerItem(
      BuildContext context, { // FIX: Removed positional 'IconData icon'
        required IconData icon, // FIX: Renamed 'Icon' to 'icon' and removed positional conflict
        required String title,
        String? route,
        VoidCallback? onTap,
      }) {
    return ListTile(
      leading: Icon(icon), // FIX: Correctly using 'Icon' widget with 'icon' parameter
      title: Text(title),
      onTap: onTap ?? () {
        Navigator.pop(context); // ড্রয়ার বন্ধ করা
        if (route != null) {
          // 'route' is nullable, so the type checker needs to know it's not null here
          // You could use route! or check for null before pushing. The previous check is sufficient.
          Navigator.pushReplacementNamed(context, route); // নির্দিষ্ট রুটে যাওয়া
        }
      },
    );
  }

  // সেটিংস ডায়ালগ দেখানোর মেথড
  void _showSettingsDialog(BuildContext context) {
    // We listen to false here because we are only reading the current state
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isBangla ? 'সেটিংস' : 'Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ভাষা টগল সুইচ
            ListTile(
              title: Text(isBangla ? 'ভাষা' : 'Language'),
              subtitle: Text(isBangla ? 'বাংলা / ইংরেজি' : 'Bangla / English'),
              trailing: Switch(
                value: isBangla,
                onChanged: (value) {
                  languageProvider.toggleLanguage();
                  Navigator.pop(context);
                },
              ),
            ),
            // থিম টগল সুইচ
            ListTile(
              title: Text(isBangla ? 'থিম' : 'Theme'),
              subtitle: Text(isBangla ? 'লাইট / ডার্ক' : 'Light / Dark'),
              trailing: Consumer<ThemeProvider>( // Use Consumer to only rebuild the Switch
                builder: (context, theme, child) => Switch(
                  value: theme.isDarkMode,
                  onChanged: (value) {
                    theme.toggleTheme();
                  },
                ),
              ),
            ),
            // নোট পপআপ টগল সুইচ
            ListTile(
              title: Text(isBangla ? 'নোট পপআপ' : 'Note Popup'),
              subtitle: Text(isBangla ? 'ক্যালকুলেশনের পর নোট যোগ করুন' : 'Add note after calculation'),
              trailing: Consumer<ThemeProvider>( // Use Consumer to only rebuild the Switch
                builder: (context, theme, child) => Switch(
                  value: theme.showNotePopupOnSave,
                  onChanged: (value) {
                    theme.setShowNotePopupOnSave(value);
                    // No need to pop here unless you want to close the dialog
                  },
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBangla ? 'ঠিক আছে' : 'OK'),
          ),
        ],
      ),
    );
  }

  // অ্যাবাউট ডায়ালগ দেখানোর মেথড
  void _showAboutDialog(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final bool isBangla = languageProvider.isBangla;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isBangla ? 'অ্যাপ সম্পর্কে' : 'About App'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isBangla ? 'বাংলা এআই ক্যালকুলেটর' : 'Bangla AI Calculator'),
            const SizedBox(height: 8),
            Text(isBangla ? 'ভার্সন: $_version' : 'Version: $_version'), // ডাইনামিক ভার্সন
            const SizedBox(height: 8),
            Text(isBangla
                ? 'একটি স্মার্ট ক্যালকুলেটর অ্যাপ যা বাংলা ভাষায় গণনা করতে সাহায্য করে।'
                : 'A smart calculator app that helps with calculations in Bangla language.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isBangla ? 'ঠিক আছে' : 'OK'),
          ),
        ],
      ),
    );
  }
}
