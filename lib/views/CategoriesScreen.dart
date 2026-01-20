import 'package:flutter/material.dart';
import 'package:miniprojet/services/database.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _isLoading = true;
  List<String> _categories = [];
  Map<String, int> _categoryCounts = {};

  final beigeBackground = const Color(0xFFF5F5F0);
  final lightGray = const Color(0xFF9E9E9E);
  final darkGray = const Color(0xFF616161);

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final snapshot = await MongoDatabase.db
          .collection(MongoDatabase.productCollectionName)
          .get();
      final products = snapshot.docs.map((doc) => doc.data()).toList();

      // Extraire les catégories uniques et compter les produits
      final categoriesSet = <String>{};
      final categoryCounts = <String, int>{};

      for (var product in products) {
        final category = product['category']?.toString();
        if (category != null && category.isNotEmpty) {
          categoriesSet.add(category);
          categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;
        }
      }

      final categories = categoriesSet.toList()..sort();

      setState(() {
        _categories = categories;
        _categoryCounts = categoryCounts;
        _isLoading = false;
      });
    } catch (e) {
      print("Error loading categories: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  IconData _getCategoryIcon(String categoryName) {
    final name = categoryName.toLowerCase();
    
    if (name.contains('watch')) return Icons.watch;
    if (name.contains('shoe') || name.contains('sneaker')) return Icons.shopping_bag;
    if (name.contains('jewel') || name.contains('diamond')) return Icons.diamond;
    if (name.contains('dress') || name.contains('woman')) return Icons.checkroom;
    if (name.contains('bag') || name.contains('handbag')) return Icons.shopping_bag;
    if (name.contains('vehicle') || name.contains('car') || name.contains('auto')) return Icons.directions_car;
    if (name.contains('top') || name.contains('shirt')) return Icons.checkroom;
    if (name.contains('phone') || name.contains('smartphone')) return Icons.smartphone;
    if (name.contains('laptop') || name.contains('computer')) return Icons.laptop;
    if (name.contains('fragrance') || name.contains('perfume')) return Icons.spa;
    if (name.contains('skincare') || name.contains('beauty')) return Icons.face;
    if (name.contains('grocery') || name.contains('food')) return Icons.shopping_basket;
    if (name.contains('home') || name.contains('decoration')) return Icons.home;
    if (name.contains('furniture') || name.contains('chair')) return Icons.chair;
    if (name.contains('motorcycle') || name.contains('bike')) return Icons.two_wheeler;
    if (name.contains('lighting') || name.contains('light')) return Icons.lightbulb;
    if (name.contains('sunglass')) return Icons.dark_mode;
    
    return Icons.category;
  }

  String _formatCategoryName(String category) {
    // Capitaliser chaque mot
    return category
        .split('-')
        .map((word) => word[0].toUpperCase() + word.substring(1))
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Catégories',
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
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                ),
              )
            : _categories.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 100,
                          color: lightGray,
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Aucune catégorie disponible',
                          style: TextStyle(
                            fontSize: 18,
                            color: darkGray,
                          ),
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadCategories,
                    color: Colors.black,
                    child: GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.85,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final category = _categories[index];
                        final categoryName = category;
                        final count = _categoryCounts[category] ?? 0;
                        final icon = _getCategoryIcon(categoryName);
                        final formattedName = _formatCategoryName(categoryName);

                        return _buildCategoryCard(
                          category: category,
                          formattedName: formattedName,
                          count: count,
                          icon: icon,
                        );
                      },
                    ),
                  ),
      ),
    );
  }

  Widget _buildCategoryCard({
    required String category,
    required String formattedName,
    required int count,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: () {
        // Naviguer vers ClientDashboard avec la catégorie sélectionnée
        Navigator.of(context).pushReplacementNamed(
          '/client',
          arguments: category,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFE0E0E0),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: beigeBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: const Color(0xFFE0E0E0),
                        width: 1,
                      ),
                    ),
                    child: Icon(
                      icon,
                      color: darkGray,
                      size: 32,
                    ),
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        formattedName,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Catégorie extraite',
                        style: TextStyle(
                          color: lightGray,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
