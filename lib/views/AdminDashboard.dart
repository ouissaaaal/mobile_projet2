import 'package:flutter/material.dart';
import 'package:miniprojet/services/database.dart';
import 'package:miniprojet/views/AdminUsersScreen.dart';
import 'package:miniprojet/views/AdminCategoriesScreen.dart';
import 'package:miniprojet/views/AdminProductsScreen.dart';
import 'package:miniprojet/views/AdminProfileScreen.dart';
import 'package:miniprojet/views/AdminSettingsScreen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _selectedIndex = 0;
  Map<String, int> _statistics = {};
  bool _isLoadingStats = true;

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoadingStats = true;
    });
    final stats = await MongoDatabase.getAdminStatistics();
    setState(() {
      _statistics = stats;
      _isLoadingStats = false;
    });
  }

  Widget _buildDrawer(BuildContext context, Map<String, dynamic>? currentUser) {
    final beigeBackground = const Color(0xFFF5F5F0);
    final lightGray = const Color(0xFF9E9E9E);
    final darkGray = const Color(0xFF616161);
    
    return Drawer(
      backgroundColor: beigeBackground,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                bottom: BorderSide(color: const Color(0xFFE0E0E0), width: 1),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: beigeBackground,
                    border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                  ),
                  child: Icon(
                    Icons.admin_panel_settings_outlined,
                    size: 30,
                    color: darkGray,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  currentUser != null
                      ? (currentUser['firstName'] != null || currentUser['lastName'] != null
                          ? '${currentUser['firstName'] ?? ''} ${currentUser['lastName'] ?? ''}'.trim()
                          : currentUser['username'] ?? currentUser['email'] ?? 'Admin')
                      : 'Admin',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currentUser?['email'] ?? 'admin@admin.com',
                  style: TextStyle(
                    color: lightGray,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.person_outline, color: darkGray),
            title: const Text('Mon Profil', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/admin-profile');
            },
          ),
          ListTile(
            leading: Icon(Icons.settings_outlined, color: darkGray),
            title: const Text('Paramètres', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/admin-settings');
            },
          ),
          Divider(color: const Color(0xFFE0E0E0), height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Gestion',
              style: TextStyle(
                color: lightGray,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.people_outline, color: darkGray),
            title: const Text('Utilisateurs', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            selected: _selectedIndex == 0,
            selectedTileColor: beigeBackground,
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _selectedIndex = 0;
              });
            },
          ),
          ListTile(
            leading: Icon(Icons.category_outlined, color: darkGray),
            title: const Text('Catégories', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            selected: _selectedIndex == 1,
            selectedTileColor: beigeBackground,
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _selectedIndex = 1;
              });
            },
          ),
          ListTile(
            leading: Icon(Icons.inventory_2_outlined, color: darkGray),
            title: const Text('Produits', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            selected: _selectedIndex == 2,
            selectedTileColor: beigeBackground,
            onTap: () {
              Navigator.pop(context);
              setState(() {
                _selectedIndex = 2;
              });
            },
          ),
          Divider(color: const Color(0xFFE0E0E0), height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Déconnexion', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              MongoDatabase.logout();
              Navigator.of(context).pushReplacementNamed('/login');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsCard() {
    if (_isLoadingStats) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.3,
        children: [
          _buildStatCard(
            icon: Icons.people_outlined,
            label: 'Utilisateurs',
            value: '${_statistics['totalUsers'] ?? 0}',
            color: Colors.black,
          ),
          _buildStatCard(
            icon: Icons.inventory_2_outlined,
            label: 'Produits',
            value: '${_statistics['totalProducts'] ?? 0}',
            color: Colors.black,
          ),
          _buildStatCard(
            icon: Icons.category_outlined,
            label: 'Catégories',
            value: '${_statistics['totalCategories'] ?? 0}',
            color: Colors.black,
          ),
          _buildStatCard(
            icon: Icons.shopping_bag_outlined,
            label: 'Clients',
            value: '${_statistics['totalClients'] ?? 0}',
            color: Colors.black,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    final lightGray = const Color(0xFF9E9E9E);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.black, size: 28),
            const SizedBox(height: 10),
            Flexible(
              child: Text(
                value,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: lightGray,
                  fontSize: 11,
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return AdminUsersScreen(onUserChanged: _loadStatistics);
      case 1:
        return AdminCategoriesScreen();
      case 2:
        return AdminProductsScreen();
      default:
        return AdminUsersScreen(onUserChanged: _loadStatistics);
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = MongoDatabase.currentUser;
    final beigeBackground = const Color(0xFFF5F5F0);

    return Scaffold(
      drawer: _buildDrawer(context, currentUser),
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            fontFamily: 'serif',
            fontWeight: FontWeight.w400,
            letterSpacing: 1,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: const Color(0xFFE0E0E0),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined, color: Colors.black),
            tooltip: 'Rafraîchir',
            onPressed: _loadStatistics,
          ),
        ],
      ),
      body: Container(
        color: beigeBackground,
        child: _selectedIndex == 0
            ? Column(
                children: [
                  _buildStatisticsCard(),
                  Expanded(
                    child: _buildCurrentScreen(),
                  ),
                ],
              )
            : _buildCurrentScreen(),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: const Color(0xFFE0E0E0), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.white,
          selectedItemColor: Colors.black,
          unselectedItemColor: const Color(0xFF9E9E9E),
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              activeIcon: Icon(Icons.people),
              label: 'Utilisateurs',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.category_outlined),
              activeIcon: Icon(Icons.category),
              label: 'Catégories',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2),
              label: 'Produits',
            ),
          ],
        ),
      ),
    );
  }
}
