import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_image_service.dart';
import '../services/profile_preferences.dart';
import '../services/transaction_export.dart';
import 'profile_settings_screen.dart';
import 'wallet_screen.dart';
import 'package:expenz/services/user_details_service.dart';
import 'package:expenz/utils/colors.dart';
import 'package:expenz/utils/constants.dart';
import 'package:expenz/widgets/profile_card.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String username = "";
  String email = "";
  int _avatar = -1;
  File? _photo;
  bool _exporting = false;

  bool _isLoading = true;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _loadUserDetails();
  }

  Future<void> _openSettings() async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => ProfileSettingsScreen(username: username, avatar: _avatar, photo: _photo)));
    if (mounted && changed == true) await _loadUserDetails();
  }

  Future<void> _exportData() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final saved = await TransactionExport.saveCsv();
      if (mounted && saved) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transactions exported.')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to export transactions. Try again.')));
    } finally { if (mounted) setState(() => _exporting = false); }
  }

  // Load user profile from Firestore
  Future<void> _loadUserDetails() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final photo = uid == null ? null : await ProfileImageService.load(uid);
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != uid) return;
      if (photo != null) await FileImage(photo).evict();
      if (!mounted) return;
      setState(() => _photo = photo);
      final userDetails = await UserService.getUserDetails();
      final preferences = await ProfilePreferences.load();

      if (!mounted) return;

      setState(() {
        username = userDetails['username'] ?? '';
        email = userDetails['email'] ?? '';
        _avatar = ProfilePreferences.parseAvatar(preferences['avatarIndex']);
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load user details.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

// Sign out without deleting Firestore records
  Future<void> _logout() async {
    if (_isLoggingOut) return;

    setState(() {
      _isLoggingOut = true;
    });

    try {
      await UserService.clearUserDetails();

      debugPrint('User signed out successfully.');

      // Wrapper automatically handles authentication changes.
      // Expenses and incomes remain stored in Firestore.
    } catch (e, stackTrace) {
      debugPrint('Logout error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to log out. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoggingOut = false;
        });
      }
    }
  }

  // Show logout confirmation
  Future<void> _showBottomSheet(BuildContext context) async {
    if (_isLoggingOut) return;

    final confirmed = await showModalBottomSheet<bool>(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      context: context,
      builder: (sheetContext) {
        return Container(
          height: 200,
          padding: const EdgeInsets.all(kDefalutPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                "Are you sure you want to log out?",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: kGrey,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kMainColor,
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext, true);
                    },
                    child: const Text(
                      "Yes",
                      style: TextStyle(
                        color: kWhite,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kMainColor,
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext, false);
                    },
                    child: const Text(
                      "No",
                      style: TextStyle(
                        color: kWhite,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );

    if (!mounted) return;

    if (confirmed == true) {
      await _logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _isLoggingOut) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: kMainColor,
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(kDefalutPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(100),
                        color: kMainColor,
                        border: Border.all(
                          color: kMainColor,
                          width: 3,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(100),
                        child: _photo != null ? Image.file(_photo!, width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const CircleAvatar(radius: 25, child: Icon(Icons.person))) : _avatar >= 0 ? CircleAvatar(radius: 25, child: Icon(ProfilePreferences.avatars[_avatar])) : Image.asset(
                          "assets/images/user.jpg",
                          width: 50,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            email,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: kGrey,
                            ),
                          ),
                          Text(
                            "Welcome $username",
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    IconButton(
                      onPressed: _openSettings,
                      icon: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: kLightGrey,
                        ),
                        child: const Icon(
                          Icons.edit,
                          color: kMainColor,
                          size: 30,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                ProfileCard(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WalletScreen())),
                  icon: Icons.wallet,
                  title: "My Wallet",
                  color: kMainColor,
                ),
                ProfileCard(
                  onTap: _openSettings,
                  icon: Icons.settings,
                  title: "Settings",
                  color: kMainColor,
                ),
                ProfileCard(
                  onTap: _exporting ? null : _exportData,
                  icon: Icons.download,
                  title: _exporting ? "Exporting..." : "Export Data",
                  color: kMainColor,
                ),
                ProfileCard(
                    onTap: () => _showBottomSheet(context),
                    icon: Icons.logout,
                    title: "Log Out",
                    color: kRed,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
