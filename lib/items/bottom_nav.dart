import 'package:flutter/material.dart';

class BottomNav extends StatelessWidget {
  const BottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      unselectedItemColor: Colors.grey[600],
      selectedItemColor: Theme.of(context).colorScheme.primary,
      showUnselectedLabels: true,
      currentIndex: 0,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.handshake_outlined),
          label: 'Partnerships'
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.business_outlined),
          label: 'Companies'
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.analytics_outlined),
          label: 'Analytics'
        ),
      ],
    );
  }
}
