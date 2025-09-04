import 'package:auto_route/auto_route.dart';
import 'package:flutter/cupertino.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

@RoutePage()
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _launchURL(String url) async {
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _shareApp(BuildContext context) async {
    await Share.share(
      'Check out this amazing Cat Show Prep app!',
      sharePositionOrigin: Rect.fromLTWH(
        0,
        0,
        MediaQuery.of(context).size.width,
        MediaQuery.of(context).size.height / 2,
      ),
    );
  }

  Future<void> _openSupport() async {
    try {
      final Uri uri = Uri(scheme: 'mailto', path: 'support@catshowprep.com');

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        debugPrint('Could not launch email client');
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Settings'),
        backgroundColor: CupertinoColors.black,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App Settings Section
              const Text(
                'App Settings',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: CupertinoColors.white,
                ),
              ),

              const SizedBox(height: 16),

              // Privacy Policy
              _buildSettingsTile(
                context: context,
                icon: CupertinoIcons.hand_raised_fill,
                title: 'Privacy Policy',
                subtitle: 'Read our privacy policy',
                onTap: () => _launchURL('https://catshowprep.com/privacy'),
              ),

              const SizedBox(height: 12),

              // Terms of Use
              _buildSettingsTile(
                context: context,
                icon: CupertinoIcons.doc_text_fill,
                title: 'Terms of Use',
                subtitle: 'Read our terms and conditions',
                onTap: () => _launchURL('https://catshowprep.com/terms'),
              ),

              const SizedBox(height: 12),

              // Share App
              _buildSettingsTile(
                context: context,
                icon: CupertinoIcons.share,
                title: 'Share App',
                subtitle: 'Share with other cat show participants',
                onTap: () => _shareApp(context),
              ),

              const SizedBox(height: 32),
              
              // Support Section
              const Text(
                'Support',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: CupertinoColors.white,
                ),
              ),

              const SizedBox(height: 16),
              
              _buildSettingsTile(
                context: context,
                icon: CupertinoIcons.mail,
                title: 'Contact Support',
                subtitle: 'Get help or send feedback',
                onTap: () {
                  _openSupport();
                },
              ),

              const SizedBox(height: 40),

              // Footer
              const Center(
                child: Text(
                  'Made with ❤️ for cat show participants',
                  style: TextStyle(
                    fontSize: 16,
                    color: CupertinoColors.systemGrey,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: CupertinoColors.black,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: CupertinoColors.systemGrey6.withOpacity(0.3), width: 1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: CupertinoColors.activeBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: CupertinoColors.activeBlue, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title, 
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle, 
                    style: const TextStyle(
                      fontSize: 14,
                      color: CupertinoColors.systemGrey,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              CupertinoIcons.chevron_right, 
              color: CupertinoColors.systemGrey, 
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
