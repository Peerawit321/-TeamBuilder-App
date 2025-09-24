import 'dart:math';
import 'package:pocketbase/pocketbase.dart';
import '../pocketbase_client.dart';

/// เติมสินค้าให้ถึงขั้นต่ำ (minCount) ถ้ายังไม่พอ
Future<void> seedProductsIfNeeded({
  String collection = 'products', // ถ้าใช้ 'ppp' เปลี่ยนตรงนี้ตอนเรียกใช้ใน main()
  int minCount = 8,
  int batch = 8,
}) async {
  try {
    // เช็คจำนวนปัจจุบัน
    final page = await pb.collection(collection).getList(page: 1, perPage: 1);
    final total = page.totalItems;
    if (total >= minCount) return;

    final rnd = Random();
    const sampleNames = [
      'Aurora Lamp',
      'Nimbus Headphones',
      'Zephyr Keyboard',
      'Volt Powerbank',
      'Lumen Desk Light',
      'Pulse Smartwatch',
      'Nebula Speaker',
      'Quark Mouse',
      'Astra Backpack',
      'Flux Charger',
      'Mistral Fan',
      'Comet USB Hub',
    ];
    const sampleDescs = [
      'High quality and durable.',
      'Minimal design with premium feel.',
      'Optimized for daily use.',
      'Lightweight and portable.',
      'Ergonomic and comfortable.',
      'Fast, reliable, and efficient.',
    ];

    final toCreate = List.generate(batch, (_) {
      final name = sampleNames[rnd.nextInt(sampleNames.length)];
      final desc = sampleDescs[rnd.nextInt(sampleDescs.length)];
      final price = (rnd.nextInt(9000) + 1000) / 100.0; // 10.00 - 100.00
      return {'name': name, 'description': desc, 'price': price};
    });

    for (final body in toCreate) {
      try {
        await pb.collection(collection).create(body: body);
      } on ClientException {
        // ข้ามถ้าสร้างบางตัวพลาด (เช่นชนซ้ำ)
      }
    }
  } on ClientException catch (e) {
    // ส่งต่อ error ถ้าสำคัญ
    rethrow;
  }
}
