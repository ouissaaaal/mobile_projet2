import 'package:flutter/material.dart';
import 'package:miniprojet/services/database.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = MongoDatabase.currentUser;
    final beigeBackground = const Color(0xFFF5F5F0);
    final lightGray = const Color(0xFF9E9E9E);
    final darkGray = const Color(0xFF616161);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mon Profil',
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
      ),
      body: Container(
        color: beigeBackground,
        child: currentUser == null
            ? Center(
                child: Text(
                  'Aucun utilisateur connecté',
                  style: TextStyle(color: lightGray, fontSize: 14),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // En-tête du profil
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                                width: 1,
                              ),
                            ),
                            child: Icon(
                              Icons.admin_panel_settings_outlined,
                              size: 50,
                              color: darkGray,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${currentUser['firstName'] ?? ''} ${currentUser['lastName'] ?? ''}'.trim().isEmpty
                                ? currentUser['username'] ?? currentUser['email'] ?? 'Admin'
                                : '${currentUser['firstName'] ?? ''} ${currentUser['lastName'] ?? ''}'.trim(),
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 24,
                              fontWeight: FontWeight.w600,
                              fontFamily: 'serif',
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: beigeBackground,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: const Color(0xFFE0E0E0),
                                width: 1,
                              ),
                            ),
                            child: const Text(
                              'ADMIN',
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    // Informations du profil
                    _buildSectionTitle('Informations personnelles', lightGray),
                    const SizedBox(height: 16),
                    _buildInfoCard(
                      icon: Icons.email_outlined,
                      label: 'Email',
                      value: currentUser['email'] ?? 'N/A',
                      beigeBackground: beigeBackground,
                      lightGray: lightGray,
                      darkGray: darkGray,
                    ),
                    const SizedBox(height: 12),
                    if (currentUser['username'] != null)
                      _buildInfoCard(
                        icon: Icons.person_outline,
                        label: 'Nom d\'utilisateur',
                        value: currentUser['username'] ?? 'N/A',
                        beigeBackground: beigeBackground,
                        lightGray: lightGray,
                        darkGray: darkGray,
                      ),
                    if (currentUser['username'] != null) const SizedBox(height: 12),
                    if (currentUser['firstName'] != null || currentUser['lastName'] != null)
                      _buildInfoCard(
                        icon: Icons.badge_outlined,
                        label: 'Nom complet',
                        value: '${currentUser['firstName'] ?? ''} ${currentUser['lastName'] ?? ''}'.trim(),
                        beigeBackground: beigeBackground,
                        lightGray: lightGray,
                        darkGray: darkGray,
                      ),
                    if (currentUser['firstName'] != null || currentUser['lastName'] != null)
                      const SizedBox(height: 12),
                    _buildInfoCard(
                      icon: Icons.shield_outlined,
                      label: 'Rôle',
                      value: 'ADMIN',
                      beigeBackground: beigeBackground,
                      lightGray: lightGray,
                      darkGray: darkGray,
                    ),
                    const SizedBox(height: 40),
                    // Statistiques
                    _buildSectionTitle('Statistiques', lightGray),
                    const SizedBox(height: 16),
                    FutureBuilder<Map<String, int>>(
                      future: MongoDatabase.getAdminStatistics(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                            ),
                          );
                        }

                        final stats = snapshot.data ?? {};
                        return Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.people_outlined,
                                label: 'Utilisateurs',
                                value: '${stats['totalUsers'] ?? 0}',
                                beigeBackground: beigeBackground,
                                lightGray: lightGray,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.inventory_2_outlined,
                                label: 'Produits',
                                value: '${stats['totalProducts'] ?? 0}',
                                beigeBackground: beigeBackground,
                                lightGray: lightGray,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<Map<String, int>>(
                      future: MongoDatabase.getAdminStatistics(),
                      builder: (context, snapshot) {
                        final stats = snapshot.data ?? {};
                        return Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.category_outlined,
                                label: 'Catégories',
                                value: '${stats['totalCategories'] ?? 0}',
                                beigeBackground: beigeBackground,
                                lightGray: lightGray,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                icon: Icons.shopping_bag_outlined,
                                label: 'Clients',
                                value: '${stats['totalClients'] ?? 0}',
                                beigeBackground: beigeBackground,
                                lightGray: lightGray,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color lightGray) {
    return Text(
      title,
      style: TextStyle(
        color: lightGray,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 1,
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color beigeBackground,
    required Color lightGray,
    required Color darkGray,
  }) {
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
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: beigeBackground,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFFE0E0E0),
                  width: 1,
                ),
              ),
              child: Icon(icon, color: darkGray, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: lightGray,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color beigeBackground,
    required Color lightGray,
  }) {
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
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: Colors.black, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: lightGray,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
