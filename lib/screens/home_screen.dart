import 'package:flutter/material.dart';
import 'package:project/screens/profile_screen.dart';
import 'package:project/screens/nfc_scan_screen.dart';
import 'package:project/theme/app_theme.dart';
import 'package:project/services/mock_api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 1;
  final PageController _pageController = PageController(initialPage: 1);
  UserProfile? _currentUser;
  bool _isLoading = false;

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _handleCardScanned(String cardId) async {
    setState(() {
      _isLoading = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fetching user profile...'),
        duration: Duration(seconds: 1),
      ),
    );

    final user = await MockApiService.fetchUser(cardId);

    setState(() {
      _currentUser = user;
      _isLoading = false;
    });

    if (user != null) {
      setState(() {
        _currentIndex = 0;
      });
      _pageController.jumpToPage(0);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unknown Card ID: $cardId'),
          backgroundColor: AppTheme.darkTheme.colorScheme.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              ProfileScreen(user: _currentUser),
              NFCScanScreen(onCardScanned: _handleCardScanned),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                backgroundColor: AppTheme.darkBackground,
                selectedItemColor: AppTheme.secondaryAccent,
                unselectedItemColor: Colors.grey.shade600,
                showSelectedLabels: false,
                showUnselectedLabels: false,
                elevation: 0,
                onTap: _onItemTapped,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_rounded, size: 28),
                    activeIcon: Icon(Icons.person_rounded, size: 32),
                    label: 'Profile',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.nfc_rounded, size: 28),
                    activeIcon: Icon(Icons.nfc_rounded, size: 32),
                    label: 'Scan',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
