import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'livre_list_view.dart';
import 'emprunt_list_view.dart';
import 'emprunt_form_view.dart';
import 'admin/admin_dashboard_view.dart';
import 'profile_view.dart';

class HomeView extends StatefulWidget {
  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _currentIndex = 0;

  final List<Widget> _membrePages = [
    LivreListView(),
    EmpruntListView(),
    ProfileView(),
  ];

  final List<Widget> _adminPages = [
    AdminDashboardView(),
    LivreListView(),
    EmpruntListView(),
    ProfileView(),
  ];

  List<Widget> get _pages {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.estAdmin ? _adminPages : _membrePages;
  }

  List<BottomNavigationBarItem> get _bottomNavItems {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (authProvider.estAdmin) {
      return [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.menu_book),
          label: 'Livres',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.library_books),
          label: 'Emprunts',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profil',
        ),
      ];
    } else {
      return [
        BottomNavigationBarItem(
          icon: Icon(Icons.menu_book),
          label: 'Catalogue',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.library_books),
          label: 'Mes Emprunts',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Profil',
        ),
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('DEVMOB-ApcPedagogie'),
        actions: [
          if (authProvider.estAdmin)
            IconButton(
              icon: Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EmpruntFormView()),
                );
              },
            ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  // Naviguer vers le profil
                  break;
                case 'logout':
                  _showLogoutDialog();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    Icon(Icons.person),
                    SizedBox(width: 8),
                    Text('Mon profil'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Déconnexion'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: _bottomNavItems,
      ),
      floatingActionButton: authProvider.estAdmin
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => EmpruntFormView()),
                );
              },
              child: Icon(Icons.add),
            )
          : null,
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Déconnexion'),
        content: Text('Êtes-vous sûr de vouloir vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).deconnecter();
            },
            child: Text('Déconnexion', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}