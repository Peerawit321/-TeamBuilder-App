import 'package:pocketbase/pocketbase.dart';
import '../pocketbase_client.dart';

class Product {
  final String id;
  final String name;
  final double price;
  final String description;
  final String? imageUrl; // URL ไฟล์จาก PocketBase (field ประเภท file)

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    this.imageUrl,
  });

  factory Product.fromRecord(RecordModel r) {
    // ชื่อ field ด้านล่างให้ตรงกับ collection ของคุณใน PocketBase
    final name = (r.data['name'] ?? '').toString();
    final description = (r.data['description'] ?? '').toString();

    // รองรับ price ทั้ง num และ string
    final rawPrice = r.data['price'];
    final price = rawPrice is num ? rawPrice.toDouble() : double.tryParse('$rawPrice') ?? 0.0;

    // ถ้ามี field 'image' เป็น file -> สร้าง URL โหลดไฟล์
    String? imageUrl;
    final img = r.data['image'];
    if (img is String && img.isNotEmpty) {
      imageUrl = pb.getFileUrl(r, img).toString();
    }

    return Product(
      id: r.id,
      name: name,
      price: price,
      description: description,
      imageUrl: imageUrl,
    );
  }
}
