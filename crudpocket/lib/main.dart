import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';
import 'models/product_model.dart';
import 'products/products_page.dart';
import 'pocketbase_client.dart';
import 'widgets/category_chip.dart';
import 'widgets/product_card.dart';
import 'widgets/review_card.dart';
import 'seed/seed_products.dart'; // ✅ เพิ่ม import สคริปต์ seed

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ seed ข้อมูลอัตโนมัติทุกครั้งที่รันแอป
  try {
    await seedProductsIfNeeded(
      collection: 'products', // ถ้าคุณใช้ 'ppp' ให้เปลี่ยนเป็น 'ppp'
      minCount: 8,            // อยากให้มีอย่างน้อยกี่ชิ้น
      batch: 8,               // ถ้าขาด เติมครั้งละกี่ชิ้น
    );
  } catch (e) {
    debugPrint('Seed error: $e');
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketBase Shop',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF2563EB),
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
            color: Colors.black87,
          ),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black87,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: const ShopPage(),
    );
  }
}

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  int _currentIndex = 0;
  List<Product> _products = [];
  bool _isLoading = true;

  static const List<Review> popularReviews = [
    Review(
      reviewerName: 'Alice C.',
      rating: 5.0,
      comment: 'Excellent product, works perfectly and the quality is superb!',
    ),
    Review(
      reviewerName: 'Bob M.',
      rating: 4.5,
      comment: 'Great value for the price. I would highly recommend it.',
    ),
    Review(
      reviewerName: 'Charlie L.',
      rating: 5.0,
      comment: 'Fast shipping and a fantastic product. Couldn\'t be happier!',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      final records = await pb.collection('products').getFullList(sort: '-created');
      setState(() {
        _products = records.map(Product.fromRecord).toList();
        _isLoading = false;
      });
    } on ClientException catch (e) {
      debugPrint('Error fetching products: ${e.response}');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      // Header
      Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFEEF2FF), Color(0xFFE0EAFF)],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.shopping_bag_outlined, size: 28),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PocketBase Shop',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
                  SizedBox(height: 4),
                  Text('Discover premium products curated for you',
                      style: TextStyle(color: Colors.black54)),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),

      // Categories
      const Text('Shop Categories',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final label in const ['All', 'New', 'Popular', 'Sale', 'Accessories'])
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: CategoryChip(label: label, onTap: () {}),
              ),
          ],
        ),
      ),
      const SizedBox(height: 28),

      const Divider(height: 32),
      const SizedBox(height: 8),

      // Top Products + View All
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Top Products',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          FilledButton.tonalIcon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductsPage()),
              );
            },
            icon: const Icon(Icons.arrow_forward_rounded),
            label: const Text('View All'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),

      // Product slider
      SizedBox(
        height: 290,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : (_products.isEmpty
                ? const Center(child: Text('No products found'))
                : PageView.builder(
                    controller: PageController(viewportFraction: 0.72, initialPage: _currentIndex),
                    padEnds: false,
                    onPageChanged: (i) => setState(() => _currentIndex = i),
                    itemCount: _products.length,
                    itemBuilder: (_, index) => ProductCard(product: _products[index]),
                  )),
      ),

      const SizedBox(height: 28),
      const Divider(height: 32),
      const SizedBox(height: 8),

      // Reviews
      const Text('Popular Reviews',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
      const SizedBox(height: 16),
      Column(
        children: popularReviews
            .map((review) => Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ReviewCard(review: review),
                ))
            .toList(),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
      ),
    );
  }
}
