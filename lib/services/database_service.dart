import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' hide Category;
import '../models/product.dart';
import '../models/category.dart';
import '../models/sale.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  DatabaseService._internal() {
    _initAuthListener();
  }

  String? _currentUserId;

  // Shop Profile details
  String _ownerName = 'Shop Owner';
  String _shopName = 'My Shop';
  String _logoUrl = '';
  String _bannerUrl = '';
  String _userEmail = '';
  String _shopPhone = '';
  String _shopCategory = 'Retail';
  String _currencySymbol = '\$';
  double _taxRate = 0.08;

  String get ownerName => _ownerName;
  String get shopName => _shopName;
  String get logoUrl => _logoUrl;
  String get bannerUrl => _bannerUrl;
  String get userEmail => _userEmail.isNotEmpty ? _userEmail : (FirebaseAuth.instance.currentUser?.email ?? '');
  String get shopPhone => _shopPhone;
  String get shopCategory => _shopCategory;
  String get currencySymbol => _currencySymbol;
  double get taxRate => _taxRate;

  final List<Category> _categories = [];
  final List<Product> _products = [];
  final List<Sale> _sales = [];

  StreamSubscription? _userDocSub;
  StreamSubscription? _categoriesSub;
  StreamSubscription? _productsSub;
  StreamSubscription? _salesSub;
  StreamSubscription? _authSub;

  final List<Function> _listeners = [];
  void addListener(Function f) => _listeners.add(f);
  void removeListener(Function f) => _listeners.remove(f);
  void _notifyListeners() {
    for (var f in _listeners) {
      f();
    }
  }

  void _initAuthListener() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        if (_currentUserId != user.uid) {
          _currentUserId = user.uid;
          _userEmail = user.email ?? '';
          _subscribeToUserData(user.uid);
        }
      } else {
        _currentUserId = null;
        _cancelSubscriptions();
        _clearData();
        _notifyListeners();
      }
    });
  }

  void _cancelSubscriptions() {
    _userDocSub?.cancel();
    _categoriesSub?.cancel();
    _productsSub?.cancel();
    _salesSub?.cancel();
  }

  void dispose() {
    _authSub?.cancel();
    _cancelSubscriptions();
  }

  void _clearData() {
    _ownerName = 'Shop Owner';
    _shopName = 'My Shop';
    _logoUrl = '';
    _bannerUrl = '';
    _userEmail = '';
    _shopPhone = '';
    _shopCategory = 'Retail';
    _currencySymbol = '\$';
    _taxRate = 0.08;
    _categories.clear();
    _products.clear();
    _sales.clear();
  }

  void _subscribeToUserData(String uid) {
    _cancelSubscriptions();

    final shopDocRef = FirebaseFirestore.instance.collection('shops').doc(uid);

    // 1. Listen to shop document
    _userDocSub = shopDocRef.snapshots().listen((doc) async {
      if (doc.exists) {
        final data = doc.data() ?? {};
        _ownerName = data['ownerName'] ?? 'Shop Owner';
        _shopName = data['shopName'] ?? 'My Shop';
        _logoUrl = data['logoUrl'] ?? '';
        _bannerUrl = data['bannerUrl'] ?? '';
        _userEmail = data['email'] ?? FirebaseAuth.instance.currentUser?.email ?? '';
        _shopPhone = data['phone'] ?? '';
        _shopCategory = data['category'] ?? 'Retail';
        _currencySymbol = data['currencySymbol'] ?? '\$';
        _taxRate = (data['taxRate'] as num?)?.toDouble() ?? 0.08;
        _notifyListeners();
      } else {
        // Create initial shop document if missing
        await shopDocRef.set({
          'ownerName': FirebaseAuth.instance.currentUser?.displayName ?? 'Shop Owner',
          'shopName': 'My Shop',
          'email': FirebaseAuth.instance.currentUser?.email ?? '',
          'category': 'Retail',
          'createdAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }
    }, onError: (e) => debugPrint('Shop doc listener error: $e'));

    // 2. Listen to user's categories subcollection
    _categoriesSub = shopDocRef.collection('categories').snapshots().listen((snapshot) async {
      _categories.clear();
      for (var doc in snapshot.docs) {
        _categories.add(Category.fromMap(doc.data()));
      }

      // Seed starter categories if brand new account with 0 categories
      if (snapshot.docs.isEmpty) {
        await _seedDefaultCategories(uid);
      }
      _notifyListeners();
    }, onError: (e) => debugPrint('Categories subcollection listener error: $e'));

    // 3. Listen to user's products subcollection
    _productsSub = shopDocRef.collection('products').snapshots().listen((snapshot) {
      _products.clear();
      for (var doc in snapshot.docs) {
        _products.add(Product.fromMap(doc.data()));
      }
      _notifyListeners();
    }, onError: (e) => debugPrint('Products subcollection listener error: $e'));

    // 4. Listen to user's sales subcollection
    _salesSub = shopDocRef.collection('sales').snapshots().listen((snapshot) {
      _sales.clear();
      for (var doc in snapshot.docs) {
        _sales.add(Sale.fromMap(doc.data()));
      }
      _sales.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      _notifyListeners();
    }, onError: (e) => debugPrint('Sales subcollection listener error: $e'));
  }

  Future<void> _seedDefaultCategories(String uid) async {
    try {
      final defaultCats = [
        Category(id: 'cat1', name: 'Groceries', description: 'Fresh produce & food items', productCount: 0, valuation: 0.0),
        Category(id: 'cat2', name: 'Breads & Bakery', description: 'Baked goods & pastries', productCount: 0, valuation: 0.0),
        Category(id: 'cat3', name: 'Beverages', description: 'Drinks, juices & bottled water', productCount: 0, valuation: 0.0),
        Category(id: 'cat4', name: 'Dairy & Eggs', description: 'Milk, butter & dairy goods', productCount: 0, valuation: 0.0),
      ];

      final batch = FirebaseFirestore.instance.batch();
      for (var cat in defaultCats) {
        final ref = FirebaseFirestore.instance.collection('shops').doc(uid).collection('categories').doc(cat.id);
        batch.set(ref, cat.toMap());
      }
      await batch.commit();
    } catch (e) {
      debugPrint('Error seeding starter categories: $e');
    }
  }

  DocumentReference? get _shopRef {
    final uid = _currentUserId ?? FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('shops').doc(uid);
  }

  // Shop Profile API
  Future<void> updateShopProfile({
    required String ownerName,
    required String shopName,
    required String phone,
    required String email,
  }) async {
    final ref = _shopRef;
    if (ref == null) return;
    await ref.update({'ownerName': ownerName, 'shopName': shopName, 'phone': phone, 'email': email});
    _ownerName = ownerName;
    _shopName = shopName;
    _shopPhone = phone;
    _userEmail = email;
    _notifyListeners();
  }

  Future<void> updateShopSettings({
    required String currencySymbol,
    required double taxRate,
  }) async {
    final ref = _shopRef;
    if (ref == null) return;
    await ref.update({'currencySymbol': currencySymbol, 'taxRate': taxRate});
    _currencySymbol = currencySymbol;
    _taxRate = taxRate;
    _notifyListeners();
  }

  Future<void> updateShopImages({
    required String logoUrl,
    required String bannerUrl,
  }) async {
    final ref = _shopRef;
    if (ref == null) return;
    await ref.update({'logoUrl': logoUrl, 'bannerUrl': bannerUrl});
    _logoUrl = logoUrl;
    _bannerUrl = bannerUrl;
    _notifyListeners();
  }

  // Categories API
  List<Category> getCategories() => List.unmodifiable(_categories);

  Future<void> addCategory(String name, String description) async {
    final ref = _shopRef;
    if (ref == null) return;
    final newDoc = ref.collection('categories').doc();
    final cat = Category(
      id: newDoc.id,
      name: name,
      description: description,
      productCount: 0,
      valuation: 0.0,
    );
    await newDoc.set(cat.toMap());
  }

  Future<void> updateCategory(String id, String name, String description) async {
    final ref = _shopRef;
    if (ref == null) return;
    await ref.collection('categories').doc(id).update({
      'name': name,
      'description': description,
    });
  }

  Future<bool> deleteCategory(String id) async {
    final ref = _shopRef;
    if (ref == null) return false;
    // Check if products exist in category
    final hasProducts = _products.any((p) => p.categoryId == id);
    if (hasProducts) return false;

    await ref.collection('categories').doc(id).delete();
    return true;
  }

  // Products API
  List<Product> getProducts() => List.unmodifiable(_products);

  Product? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  String getNextProductId() {
    final ref = _shopRef;
    if (ref == null) return DateTime.now().millisecondsSinceEpoch.toString();
    return ref.collection('products').doc().id;
  }

  Future<void> addProduct(Product p) async {
    final ref = _shopRef;
    if (ref == null) return;
    final docId = p.id.isEmpty ? ref.collection('products').doc().id : p.id;
    final finalProduct = p.copyWith(id: docId);
    await ref.collection('products').doc(docId).set(finalProduct.toMap());
    await _updateCategoryStatInFirestore(finalProduct.categoryId);
  }

  Future<void> updateProduct(Product updatedProduct) async {
    final ref = _shopRef;
    if (ref == null) return;
    final oldProduct = getProductById(updatedProduct.id);
    final oldCategoryId = oldProduct?.categoryId;

    await ref.collection('products').doc(updatedProduct.id).set(updatedProduct.toMap());

    if (oldCategoryId != null) {
      await _updateCategoryStatInFirestore(oldCategoryId);
      if (oldCategoryId != updatedProduct.categoryId) {
        await _updateCategoryStatInFirestore(updatedProduct.categoryId);
      }
    } else {
      await _updateCategoryStatInFirestore(updatedProduct.categoryId);
    }
  }

  Future<void> deleteProduct(String id) async {
    final ref = _shopRef;
    if (ref == null) return;
    final product = getProductById(id);
    if (product != null) {
      await ref.collection('products').doc(id).delete();
      await _updateCategoryStatInFirestore(product.categoryId);
    }
  }

  Future<void> adjustStock(String id, int adjustment) async {
    final ref = _shopRef;
    if (ref == null) return;
    final product = getProductById(id);
    if (product != null) {
      final newQty = (product.quantity + adjustment).clamp(0, 999999);
      await ref.collection('products').doc(id).update({'quantity': newQty});
      await _updateCategoryStatInFirestore(product.categoryId);
    }
  }

  Future<void> _updateCategoryStatInFirestore(String catId) async {
    final ref = _shopRef;
    if (ref == null) return;
    try {
      final productsSnapshot = await ref
          .collection('products')
          .where('categoryId', isEqualTo: catId)
          .get();

      int count = productsSnapshot.docs.length;
      double valuation = 0.0;
      for (var doc in productsSnapshot.docs) {
        final p = Product.fromMap(doc.data());
        valuation += p.price * p.quantity;
      }

      final catDocRef = ref.collection('categories').doc(catId);
      final catDoc = await catDocRef.get();
      if (catDoc.exists) {
        await catDocRef.update({
          'productCount': count,
          'valuation': valuation,
        });
      }
    } catch (e) {
      debugPrint('Error updating category stats: $e');
    }
  }

  // Sales API
  List<Sale> getSales() => List.unmodifiable(_sales);

  Future<void> recordSale(List<SaleItem> items, double discount, String paymentMethod) async {
    final ref = _shopRef;
    if (ref == null) return;

    final subtotal = items.fold<double>(0.0, (prev, item) => prev + item.totalPrice);
    final tax = subtotal * _taxRate;
    final total = (subtotal + tax - discount).clamp(0.0, 999999.0);

    final timestampStr = DateTime.now().millisecondsSinceEpoch.toString().substring(7);
    final saleId = 'TXN-$timestampStr';
    final sale = Sale(
      id: saleId,
      dateTime: DateTime.now(),
      items: items,
      subtotal: subtotal,
      tax: tax,
      discount: discount,
      total: total,
      paymentMethod: paymentMethod,
    );

    final batch = FirebaseFirestore.instance.batch();

    // Save sale doc
    final saleRef = ref.collection('sales').doc(saleId);
    batch.set(saleRef, sale.toMap());

    // Deduct stock
    final Set<String> categoriesToUpdate = {};
    for (var item in items) {
      final productRef = ref.collection('products').doc(item.product.id);
      final newQty = (item.product.quantity - item.quantity).clamp(0, 999999);
      batch.update(productRef, {'quantity': newQty});
      categoriesToUpdate.add(item.product.categoryId);
    }

    await batch.commit();

    // Revalue categories
    for (var catId in categoriesToUpdate) {
      await _updateCategoryStatInFirestore(catId);
    }
  }

  // Basic Statistics API
  int get totalProductsCount => _products.length;
  int get lowStockProductsCount => _products.where((p) => p.isLowStock).length;

  double get todaySalesRevenue {
    final now = DateTime.now();
    return _sales
        .where((s) => s.dateTime.year == now.year && s.dateTime.month == now.month && s.dateTime.day == now.day)
        .fold<double>(0.0, (prev, s) => prev + s.total);
  }

  double get monthlySalesRevenue {
    final now = DateTime.now();
    return _sales
        .where((s) => s.dateTime.year == now.year && s.dateTime.month == now.month)
        .fold<double>(0.0, (prev, s) => prev + s.total);
  }

  // Advanced Timeline Analytics for Reports Dashboard
  Map<String, dynamic> getAnalyticsData(String timeline) {
    final now = DateTime.now();
    List<Sale> filteredSales = [];

    if (timeline == 'Today') {
      filteredSales = _sales.where((s) =>
        s.dateTime.year == now.year &&
        s.dateTime.month == now.month &&
        s.dateTime.day == now.day
      ).toList();
    } else if (timeline == 'This Week') {
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      final cleanStart = DateTime(startOfWeek.year, startOfWeek.month, startOfWeek.day);
      filteredSales = _sales.where((s) => s.dateTime.isAfter(cleanStart.subtract(const Duration(seconds: 1)))).toList();
    } else if (timeline == 'This Month') {
      filteredSales = _sales.where((s) =>
        s.dateTime.year == now.year && s.dateTime.month == now.month
      ).toList();
    } else { // This Year
      filteredSales = _sales.where((s) => s.dateTime.year == now.year).toList();
    }

    final totalRevenue = filteredSales.fold<double>(0.0, (prev, s) => prev + s.total);

    // Calculate COGS and profit margin
    double totalCost = 0.0;
    final Map<String, int> productQuantitySold = {};
    final Map<String, Product> productLookup = {};

    for (var sale in filteredSales) {
      for (var item in sale.items) {
        totalCost += item.product.cost * item.quantity;
        productQuantitySold[item.product.id] = (productQuantitySold[item.product.id] ?? 0) + item.quantity;
        productLookup[item.product.id] = item.product;
      }
    }

    final estimatedProfit = totalRevenue - totalCost;
    final avgTicketSize = filteredSales.isEmpty ? 0.0 : totalRevenue / filteredSales.length;

    // Top selling items
    final sortedProductEntries = productQuantitySold.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final List<Map<String, dynamic>> topProducts = sortedProductEntries.take(5).map((e) {
      final prod = productLookup[e.key] ?? Product(id: e.key, name: 'Product', sku: '', price: 0, cost: 0, quantity: 0, lowStockThreshold: 0, imageUrl: '', categoryId: '');
      return {
        'product': prod,
        'quantitySold': e.value,
      };
    }).toList();

    return {
      'revenue': totalRevenue,
      'profit': estimatedProfit,
      'avgTicket': avgTicketSize,
      'salesCount': filteredSales.length,
      'topProducts': topProducts,
    };
  }

  Future<bool> syncLocalDataToFirestore() async {
    _notifyListeners();
    return true;
  }
}