import 'package:flutter/material.dart';
import 'package:miniprojet/services/FavoritesService.dart';

class SearchHistoryScreen extends StatelessWidget {
  const SearchHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favoritesService = FavoritesService();
    final beigeBackground = const Color(0xFFF5F5F0);
    final lightGray = const Color(0xFF9E9E9E);
    final darkGray = const Color(0xFF616161);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Historique de recherche',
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
          ValueListenableBuilder<List<String>>(
            valueListenable: favoritesService.searchHistory,
            builder: (context, history, child) {
              if (history.isEmpty) {
                return const SizedBox.shrink();
              }
              return IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.black),
                tooltip: 'Vider l\'historique',
                onPressed: () {
                  _showClearHistoryDialog(context, favoritesService);
                },
              );
            },
          ),
        ],
      ),
      body: Container(
        color: beigeBackground,
        child: ValueListenableBuilder<List<String>>(
          valueListenable: favoritesService.searchHistory,
          builder: (context, history, child) {
            if (history.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history,
                      size: 100,
                      color: lightGray,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Aucun historique',
                      style: TextStyle(
                        fontSize: 20,
                        color: darkGray,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Vos recherches récentes apparaîtront ici',
                      style: TextStyle(
                        fontSize: 14,
                        color: lightGray,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final query = history[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFE0E0E0),
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: beigeBackground,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.search,
                        color: darkGray,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      query,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.close, color: lightGray),
                      onPressed: () {
                        favoritesService.removeFromSearchHistory(query);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('"$query" supprimé de l\'historique'),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      },
                    ),
                    onTap: () {
                      // Naviguer vers ClientDashboard avec la recherche
                      Navigator.of(context).pushReplacementNamed(
                        '/client',
                        arguments: {'search': query},
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showClearHistoryDialog(
    BuildContext context,
    FavoritesService favoritesService,
  ) {
    final lightGray = const Color(0xFF9E9E9E);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        title: const Text(
          'Vider l\'historique',
          style: TextStyle(color: Colors.black),
        ),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer tout l\'historique de recherche ?',
          style: TextStyle(color: lightGray),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler', style: TextStyle(color: lightGray)),
          ),
          TextButton(
            onPressed: () {
              favoritesService.clearSearchHistory();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Historique vidé'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Vider', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
