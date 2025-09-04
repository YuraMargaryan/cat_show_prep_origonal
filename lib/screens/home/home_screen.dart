import 'package:cat_show_prep/screens/cats/cats_screen.dart';
import 'package:cat_show_prep/screens/notes/notes_screen.dart';
import 'package:cat_show_prep/screens/preparation/preparation_screen.dart';
import 'package:cat_show_prep/screens/shows/shows_screen.dart';
import 'package:cat_show_prep/screens/settings/settings_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:auto_route/auto_route.dart';

@RoutePage()
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const PreparationScreen(),
    const ShowsScreen(),
    const CatsScreen(),
    const NotesScreen(),
    const SettingsScreen(),
  ];

  final List<BottomNavigationBarItem> _navigationItems = [
    const BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.checkmark_circle),
      activeIcon: Icon(CupertinoIcons.checkmark_circle_fill),
      label: 'Preparation',
    ),
    const BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.calendar),
      activeIcon: Icon(CupertinoIcons.calendar),
      label: 'Shows',
    ),
    const BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.person_circle),
      activeIcon: Icon(CupertinoIcons.person_circle_fill),
      label: 'Pets',
    ),
    const BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.doc_text),
      activeIcon: Icon(CupertinoIcons.doc_text_fill),
      label: 'Notes',
    ),
    const BottomNavigationBarItem(
      icon: Icon(CupertinoIcons.settings),
      activeIcon: Icon(CupertinoIcons.settings),
      label: 'Settings',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        items: _navigationItems,
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        activeColor: CupertinoColors.activeBlue,
        inactiveColor: CupertinoColors.systemGrey2,
        backgroundColor: CupertinoColors.black,
        border: const Border(
          top: BorderSide(
            color: CupertinoColors.systemGrey6,
            width: 0.5,
          ),
        ),
      ),
      tabBuilder: (context, index) {
        return _screens[index];
      },
    );
  }
}
