import 'package:flutter/material.dart';
import 'package:miniprojet/services/database.dart';
import 'package:miniprojet/services/ShoppingCartService.dart';
import 'package:miniprojet/services/FavoritesService.dart';

class ClientDashboard extends StatefulWidget {
  final String? initialCategory;
  
  const ClientDashboard({super.key, this.initialCategory});

  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  final ShoppingCartService _cartService = ShoppingCartService();
  final FavoritesService _favoritesService = FavoritesService();
  final TextEditingController _searchController = TextEditingController();
  bool _isLoading = true;
  List<Map<String, dynamic>> _allProducts = [];
  List<Map<String, dynamic>> _filteredProducts = [];
  List<String> _categories = [];
  String? _selectedCategory;
  String _searchQuery = '';
  bool _isSearching = false;
  
  final int _itemsPerPage = 12;
  int _currentPage = 0;
  
  @override
  void initState() {
    super.initState();
    _loadProducts();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args != null) {
        if (args is Map && args['search'] != null) {
          final searchQuery = args['search'] as String;
          _searchController.text = searchQuery;
          _searchQuery = searchQuery;
          _performSearch(searchQuery);
        } else if (args is String) {
          _selectedCategory = args;
          _filterByCategory(args);
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    if (!MongoDatabase.isConnected) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final snapshot = await MongoDatabase.db.collection(MongoDatabase.productCollectionName).get();
    final products = snapshot.docs.map((doc) {
      final data = doc.data();
      data['_id'] = doc.id;
      return data;
    }).toList();

    products.sort((a, b) {
      final aDate = a['createdAt'];
      final bDate = b['createdAt'];
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return (bDate as Comparable).compareTo(aDate);
    });

    final categoriesSet = <String>{};
    for (var product in products) {
      final category = product['category']?.toString();
      if (category != null && category.isNotEmpty) {
        categoriesSet.add(category);
      }
    }
    final categories = categoriesSet.toList()..sort();

    setState(() {
      _allProducts = products;
      _categories = categories;
      _selectedCategory = widget.initialCategory;
      if (widget.initialCategory != null) {
        _filteredProducts = _allProducts
            .where((p) => p['category']?.toString() == widget.initialCategory)
            .toList();
      } else {
        _filteredProducts = products;
      }
      _currentPage = 0;
      _isLoading = false;
    });
    
    if (_searchQuery.isNotEmpty) {
      _performSearch(_searchQuery);
    }
  }

  void _filterByCategory(String? category) {
    setState(() {
      _selectedCategory = category;
      _searchQuery = '';
      _searchController.clear();
      _isSearching = false;
      if (category == null) {
        _filteredProducts = _allProducts;
      } else {
        _filteredProducts = _allProducts
            .where((p) => p['category']?.toString() == category)
            .toList();
      }
      _currentPage = 0;
    });
  }

  void _performSearch(String query) {
    if (query.trim().isEmpty) {
      setState(() {
        _searchQuery = '';
        _isSearching = false;
        _selectedCategory = null;
        _filteredProducts = _allProducts;
        _currentPage = 0;
      });
      return;
    }

    _favoritesService.addToSearchHistory(query);

    setState(() {
      _searchQuery = query.trim();
      _isSearching = true;
      _selectedCategory = null;
      
      _filteredProducts = _allProducts.where((product) {
        final title = (product['title'] ?? '').toString().toLowerCase();
        final description = (product['description'] ?? '').toString().toLowerCase();
        final category = (product['category'] ?? '').toString().toLowerCase();
        final brand = (product['brand'] ?? '').toString().toLowerCase();
        final searchLower = query.toLowerCase();
        
        return title.contains(searchLower) ||
            description.contains(searchLower) ||
            category.contains(searchLower) ||
            brand.contains(searchLower);
      }).toList();
      
      _filteredProducts.sort((a, b) {
        final aDate = a['createdAt'];
        final bDate = b['createdAt'];
        if (aDate == null && bDate == null) return 0;
        if (aDate == null) return 1;
        if (bDate == null) return -1;
        return (bDate as Comparable).compareTo(aDate);
      });
      
      _currentPage = 0;
    });
  }

  List<Map<String, dynamic>> get _paginatedProducts {
    final startIndex = _currentPage * _itemsPerPage;
    final endIndex = (startIndex + _itemsPerPage).clamp(0, _filteredProducts.length);
    return _filteredProducts.sublist(startIndex, endIndex);
  }

  int get _totalPages => (_filteredProducts.length / _itemsPerPage).ceil();

  void _goToPage(int page) {
    setState(() {
      _currentPage = page.clamp(0, _totalPages - 1);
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
                    Icons.person,
                    size: 30,
                    color: darkGray,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  currentUser != null
                      ? (currentUser['firstName'] != null || currentUser['lastName'] != null
                          ? '${currentUser['firstName'] ?? ''} ${currentUser['lastName'] ?? ''}'.trim()
                          : currentUser['username'] ?? currentUser['email'] ?? 'Utilisateur')
                      : 'Utilisateur',
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  currentUser?['email'] ?? 'email@example.com',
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
              Navigator.of(context).pushNamed('/profile');
            },
          ),
          ListTile(
            leading: Icon(Icons.settings_outlined, color: darkGray),
            title: const Text('Paramètres', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/settings');
            },
          ),
          Divider(color: const Color(0xFFE0E0E0), height: 1),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Liens rapides',
              style: TextStyle(
                color: lightGray,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.shopping_cart_outlined, color: darkGray),
            title: const Text('Mon Panier', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            trailing: ValueListenableBuilder<List<Map<String, dynamic>>>(
              valueListenable: _cartService.cart,
              builder: (context, cartItems, child) {
                return cartItems.isNotEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${cartItems.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
              },
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/cart');
            },
          ),
          ListTile(
            leading: Icon(Icons.home_outlined, color: darkGray),
            title: const Text('Accueil', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: Icon(Icons.category_outlined, color: darkGray),
            title: const Text('Catégories', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/categories');
            },
          ),
          ListTile(
            leading: Icon(Icons.favorite_outline, color: darkGray),
            title: const Text('Favoris', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/favorites');
            },
          ),
          ListTile(
            leading: Icon(Icons.history, color: darkGray),
            title: const Text('Historique', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
            onTap: () {
              Navigator.pop(context);
              Navigator.of(context).pushNamed('/search-history');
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

  @override
  Widget build(BuildContext context) {
    final currentUser = MongoDatabase.currentUser;
    final beigeBackground = const Color(0xFFF5F5F0);
    final lightGray = const Color(0xFF9E9E9E);
    final darkGray = const Color(0xFF616161);
    
    return Scaffold(
      drawer: _buildDrawer(context, currentUser),
      appBar: AppBar(
        title: const Text(
          'MARKETPLACE',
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
          ValueListenableBuilder<List<Map<String, dynamic>>>(
            valueListenable: _cartService.cart,
            builder: (context, cartItems, child) {
              return Badge(
                label: Text(cartItems.length.toString()),
                isLabelVisible: cartItems.isNotEmpty,
                backgroundColor: Colors.black,
                child: IconButton(
                  icon: Icon(Icons.shopping_cart_outlined, color: Colors.black),
                  tooltip: 'Voir le panier',
                  onPressed: () {
                    Navigator.of(context).pushNamed('/cart');
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh_outlined, color: Colors.black),
            tooltip: 'Rafraîchir les produits',
            onPressed: _loadProducts,
          ),
        ],
      ),
      body: Container(
        color: beigeBackground,
        child: _isLoading
            ? Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                ),
              )
            : !MongoDatabase.isConnected
                ? Center(
                    child: Text(
                      'Base de données non connectée.\nLes produits ne peuvent pas être chargés.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: lightGray, fontSize: 14),
                    ),
                  )
                : _allProducts.isEmpty
                    ? RefreshIndicator(
                        onRefresh: _loadProducts,
                        color: Colors.black,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: SizedBox(
                            height: 400,
                            child: Center(
                              child: Text(
                                'Aucun produit disponible.\nTirez vers le bas pour rafraîchir.',
                                style: TextStyle(color: lightGray, fontSize: 14),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ),
                      )
                    : Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          color: beigeBackground,
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _isSearching
                                          ? Colors.black
                                          : const Color(0xFFE0E0E0),
                                      width: 1,
                                    ),
                                  ),
                                  child: TextField(
                                    controller: _searchController,
                                    style: const TextStyle(color: Colors.black),
                                    decoration: InputDecoration(
                                      hintText: 'Rechercher un produit...',
                                      hintStyle: TextStyle(color: lightGray),
                                      prefixIcon: Icon(
                                        Icons.search_outlined,
                                        color: lightGray,
                                        size: 20,
                                      ),
                                      suffixIcon: _searchController.text.isNotEmpty
                                          ? IconButton(
                                              icon: Icon(
                                                Icons.clear,
                                                color: lightGray,
                                                size: 20,
                                              ),
                                              onPressed: () {
                                                _searchController.clear();
                                                _performSearch('');
                                              },
                                            )
                                          : null,
                                      border: InputBorder.none,
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                    ),
                                    onSubmitted: (value) {
                                      _performSearch(value);
                                    },
                                    onChanged: (value) {
                                      if (value.isEmpty) {
                                        _performSearch('');
                                      }
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                                ),
                                child: IconButton(
                                  icon: Icon(Icons.history, color: Colors.black),
                                  tooltip: 'Historique de recherche',
                                  onPressed: () {
                                    Navigator.of(context).pushNamed('/search-history');
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 60,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          color: beigeBackground,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: FilterChip(
                                  label: Text(
                                    'Tous',
                                    style: TextStyle(
                                      color: (_selectedCategory == null && !_isSearching)
                                          ? Colors.white
                                          : Colors.black,
                                      ),
                                    ),
                                  selected: _selectedCategory == null && !_isSearching,
                                  selectedColor: Colors.black,
                                  checkmarkColor: Colors.white,
                                  backgroundColor: Colors.white,
                                  labelStyle: TextStyle(
                                    color: (_selectedCategory == null && !_isSearching)
                                        ? Colors.white
                                        : Colors.black,
                                  ),
                                  side: BorderSide(
                                    color: _selectedCategory == null && !_isSearching
                                        ? Colors.black
                                        : const Color(0xFFE0E0E0),
                                    width: 1,
                                  ),
                                  onSelected: (_) {
                                    _searchController.clear();
                                    _filterByCategory(null);
                                  },
                                  avatar: _selectedCategory == null && !_isSearching
                                      ? const Icon(Icons.check, size: 18, color: Colors.white)
                                      : null,
                                ),
                              ),
                              ..._categories.map((category) {
                                final isSelected = _selectedCategory == category;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(
                                      category,
                                      style: TextStyle(
                                        color: isSelected ? Colors.white : Colors.black,
                                      ),
                                    ),
                                    selected: isSelected,
                                    selectedColor: Colors.black,
                                    checkmarkColor: Colors.white,
                                    backgroundColor: Colors.white,
                                    labelStyle: TextStyle(
                                      color: isSelected ? Colors.white : Colors.black,
                                    ),
                                    side: BorderSide(
                                      color: isSelected
                                          ? Colors.black
                                          : const Color(0xFFE0E0E0),
                                      width: 1,
                                    ),
                                    onSelected: (_) => _filterByCategory(category),
                                    avatar: isSelected
                                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                                        : null,
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                        Container(
                          color: beigeBackground,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          child: Row(
                            children: [
                              Text(
                                '${_filteredProducts.length} produit(s)',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: lightGray,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (_isSearching)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    side: BorderSide(color: const Color(0xFFE0E0E0), width: 1),
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.search, size: 14, color: Colors.black),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            'Recherche: $_searchQuery',
                                            style: const TextStyle(fontSize: 12, color: Colors.black),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    onDeleted: () {
                                      _searchController.clear();
                                      _performSearch('');
                                    },
                                    deleteIcon: Icon(Icons.close, size: 18, color: lightGray),
                                  ),
                                )
                              else if (_selectedCategory != null)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8),
                                  child: Chip(
                                    backgroundColor: Colors.white,
                                    side: BorderSide(color: const Color(0xFFE0E0E0), width: 1),
                                    label: Text(
                                      'Catégorie: $_selectedCategory',
                                      style: const TextStyle(fontSize: 12, color: Colors.black),
                                    ),
                                    onDeleted: () => _filterByCategory(null),
                                    deleteIcon: Icon(Icons.close, size: 18, color: lightGray),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Container(
                            color: beigeBackground,
                            child: RefreshIndicator(
                              onRefresh: _loadProducts,
                              color: Colors.black,
                              child: GridView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.all(8),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.58,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                              itemCount: _paginatedProducts.length,
                              itemBuilder: (context, index) {
                                final p = _paginatedProducts[index];
                                final rating = (p['rating'] as Map<String, dynamic>?) ?? {};
                                final finalPrice = p['discountPercentage'] != null && p['price'] != null
                                    ? ((p['price'] as num) * (1 - (p['discountPercentage'] as num) / 100))
                                    : p['price'];

                                return Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    color: Colors.white,
                                    border: Border.all(
                                      color: const Color(0xFFE0E0E0),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.05),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        flex: 3,
                                        child: Stack(
                                          children: [
                                            Container(
                                              width: double.infinity,
                                              decoration: BoxDecoration(
                                                borderRadius: const BorderRadius.vertical(
                                                  top: Radius.circular(16),
                                                ),
                                                color: beigeBackground,
                                              ),
                                              child: ClipRRect(
                                                borderRadius: const BorderRadius.vertical(
                                                  top: Radius.circular(16),
                                                ),
                                                child: p['image'] != null
                                                    ? Image.network(
                                                        p['image'],
                                                        width: double.infinity,
                                                        fit: BoxFit.cover,
                                                        loadingBuilder: (context, child, loadingProgress) {
                                                          if (loadingProgress == null) return child;
                                                          return Container(
                                                            color: beigeBackground,
                                                            child: Center(
                                                              child: CircularProgressIndicator(
                                                                value: loadingProgress.expectedTotalBytes != null
                                                                    ? loadingProgress.cumulativeBytesLoaded /
                                                                        loadingProgress.expectedTotalBytes!
                                                                    : null,
                                                                strokeWidth: 2,
                                                                valueColor: AlwaysStoppedAnimation<Color>(
                                                                  Colors.black,
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        errorBuilder: (_, __, ___) => Container(
                                                          color: beigeBackground,
                                                          child: Icon(
                                                            Icons.image_not_supported,
                                                            size: 40,
                                                            color: lightGray,
                                                          ),
                                                        ),
                                                      )
                                                    : Icon(
                                                        Icons.shopping_bag_outlined,
                                                        size: 40,
                                                        color: lightGray,
                                                      ),
                                              ),
                                            ),
                                            if (p['discountPercentage'] != null)
                                              Positioned(
                                                top: 10,
                                                right: 10,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: 8, vertical: 5),
                                                  decoration: BoxDecoration(
                                                    color: Colors.red,
                                                    borderRadius: BorderRadius.circular(20),
                                                  ),
                                                  child: Text(
                                                    '-${p['discountPercentage']}%',
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            Positioned(
                                              bottom: 10,
                                              right: 10,
                                              child: ValueListenableBuilder<List<Map<String, dynamic>>>(
                                                valueListenable: _favoritesService.favorites,
                                                builder: (context, favorites, child) {
                                                  final isFavorite = _favoritesService.isFavorite(p);
                                                  return Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.white.withValues(alpha: 0.9),
                                                      shape: BoxShape.circle,
                                                      border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                                                    ),
                                                    child: IconButton(
                                                      icon: Icon(
                                                        isFavorite ? Icons.favorite : Icons.favorite_outline,
                                                        color: isFavorite ? Colors.red : Colors.black,
                                                        size: 20,
                                                      ),
                                                      onPressed: () {
                                                        if (isFavorite) {
                                                          _favoritesService.removeFromFavorites(p);
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text('${p['title']} retiré des favoris'),
                                                              duration: const Duration(seconds: 2),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        } else {
                                                          _favoritesService.addToFavorites(p);
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text('${p['title']} ajouté aux favoris'),
                                                              duration: const Duration(seconds: 2),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                        }
                                                      },
                                                      padding: const EdgeInsets.all(8),
                                                      constraints: const BoxConstraints(),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                            if (rating['rate'] != null)
                                              Positioned(
                                                top: 10,
                                                left: 10,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                      horizontal: 6, vertical: 4),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white.withValues(alpha: 0.9),
                                                    borderRadius: BorderRadius.circular(12),
                                                    border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      const Icon(
                                                        Icons.star,
                                                        size: 12,
                                                        color: Colors.amber,
                                                      ),
                                                      const SizedBox(width: 2),
                                                      Text(
                                                        '${rating['rate']}',
                                                        style: const TextStyle(
                                                          color: Colors.black,
                                                          fontSize: 10,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      Expanded(
                                        flex: 2,
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  if (p['brand'] != null)
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(
                                                          horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: beigeBackground,
                                                        borderRadius: BorderRadius.circular(4),
                                                        border: Border.all(color: const Color(0xFFE0E0E0), width: 1),
                                                      ),
                                                      child: Text(
                                                        p['brand']!.toUpperCase(),
                                                        style: TextStyle(
                                                          fontSize: 8,
                                                          color: darkGray,
                                                          fontWeight: FontWeight.bold,
                                                          letterSpacing: 0.5,
                                                        ),
                                                      ),
                                                    ),
                                                  if (p['brand'] != null) const SizedBox(height: 4),
                                                  Text(
                                                    p['title'] ?? '',
                                                    maxLines: 2,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.black,
                                                      height: 1.2,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    crossAxisAlignment: CrossAxisAlignment.end,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          if (p['discountPercentage'] != null)
                                                            Text(
                                                              '${p['price']} \$',
                                                              style: TextStyle(
                                                                fontSize: 9,
                                                                color: lightGray,
                                                                decoration: TextDecoration.lineThrough,
                                                              ),
                                                            ),
                                                          Text(
                                                            '${finalPrice?.toStringAsFixed(2) ?? '-'} \$',
                                                            style: const TextStyle(
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.bold,
                                                              color: Colors.black,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      if (p['stock'] != null)
                                                        Container(
                                                          padding: const EdgeInsets.symmetric(
                                                              horizontal: 6, vertical: 3),
                                                          decoration: BoxDecoration(
                                                            color: (p['stock'] as int) > 0
                                                                ? Colors.green.withValues(alpha: 0.1)
                                                                : Colors.red.withValues(alpha: 0.1),
                                                            borderRadius: BorderRadius.circular(8),
                                                            border: Border.all(
                                                              color: (p['stock'] as int) > 0
                                                                  ? Colors.green
                                                                  : Colors.red,
                                                              width: 1,
                                                            ),
                                                          ),
                                                          child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              Icon(
                                                                Icons.check_circle,
                                                                size: 10,
                                                                color: (p['stock'] as int) > 0
                                                                    ? Colors.green
                                                                    : Colors.red,
                                                              ),
                                                              const SizedBox(width: 3),
                                                              Text(
                                                                '${p['stock']}',
                                                                style: TextStyle(
                                                                  fontSize: 9,
                                                                  fontWeight: FontWeight.bold,
                                                                  color: (p['stock'] as int) > 0
                                                                      ? Colors.green
                                                                      : Colors.red,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                                        child: SizedBox(
                                          width: double.infinity,
                                          child: ElevatedButton.icon(
                                            onPressed: () {
                                              _cartService.addToCart(p);
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: Text('${p['title']} ajouté au panier!'),
                                                  duration: const Duration(seconds: 2),
                                                  backgroundColor: Colors.green,
                                                ),
                                              );
                                            },
                                            icon: const Icon(Icons.add_shopping_cart_outlined, size: 16),
                                            label: const Text(
                                              'Ajouter au panier',
                                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.black,
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              padding: const EdgeInsets.symmetric(vertical: 8),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              ),
                            ),
                          ),
                        ),
                        if (_totalPages > 1)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                            decoration: BoxDecoration(
                              color: beigeBackground,
                              border: Border(
                                top: BorderSide(color: const Color(0xFFE0E0E0), width: 1),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.chevron_left, color: Colors.black),
                                  onPressed: _currentPage > 0
                                      ? () => _goToPage(_currentPage - 1)
                                      : null,
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: BorderSide(color: const Color(0xFFE0E0E0), width: 1),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ...List.generate(
                                  _totalPages < 3 ? _totalPages : 3,
                                  (i) {
                                    int pageIndex;
                                    if (_currentPage < 2) {
                                      pageIndex = i;
                                    } else if (_currentPage >= _totalPages - 2) {
                                      pageIndex = _totalPages - 3 + i;
                                    } else {
                                      pageIndex = _currentPage - 1 + i;
                                    }
                                    
                                    pageIndex = pageIndex.clamp(0, _totalPages - 1);
                                    
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 4),
                                      child: TextButton(
                                        onPressed: () => _goToPage(pageIndex),
                                        style: TextButton.styleFrom(
                                          backgroundColor: _currentPage == pageIndex
                                              ? Colors.black
                                              : Colors.white,
                                          side: BorderSide(
                                            color: _currentPage == pageIndex
                                                ? Colors.black
                                                : const Color(0xFFE0E0E0),
                                            width: 1,
                                          ),
                                          minimumSize: const Size(40, 40),
                                          padding: EdgeInsets.zero,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                        ),
                                        child: Text(
                                          '${pageIndex + 1}',
                                          style: TextStyle(
                                            color: _currentPage == pageIndex
                                                ? Colors.white
                                                : Colors.black,
                                            fontSize: 14,
                                            fontWeight: _currentPage == pageIndex
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(width: 8),
                                IconButton(
                                  icon: const Icon(Icons.chevron_right, color: Colors.black),
                                  onPressed: _currentPage < _totalPages - 1
                                      ? () => _goToPage(_currentPage + 1)
                                      : null,
                                  style: IconButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    side: BorderSide(color: const Color(0xFFE0E0E0), width: 1),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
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
}
