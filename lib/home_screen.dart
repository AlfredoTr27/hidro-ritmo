import 'package:flutter/material.dart';
import 'package:hydroritmo/pages/login_page.dart';
import 'pages/meta_diaria_page.dart';
import 'pages/historial_page.dart';
import 'pages/config_page.dart';
import 'pages/users_page.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  final VoidCallback onLogout;

  const HomeScreen({
    super.key,
    required this.userId,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final int _meta = 2000; 
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      MetaDiariaPage(
        meta: _meta,
        userId: widget.userId,
        onAgregar: (_) {},
      ),
      HistorialPage(userId: widget.userId),
      ConfigPage(
        onLogout: () {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false,
          );
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('HydroRitmo'),
        backgroundColor: const Color(0xFF5FA3D2),
        actions: [
          IconButton(
            icon: const Icon(Icons.group),
            tooltip: 'Usuarios registrados',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const UsersPage()),
              );
            },
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF5FA3D2),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_drink),
            label: 'Meta diaria',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'Historial',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Configuración',
          ),
        ],
      ),
    );
  }
}
