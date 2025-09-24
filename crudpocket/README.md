นาย พีรวิชญ์ พันธ์ทอง 65114540435

1. ตั้งค่า Flutter + PocketBase

คุณสร้างแอป Flutter เชื่อมต่อกับ PocketBase (รันด้วย pocketbase.exe serve)

ใช้ package pocketbase: ^0.23.0 ใน pubspec.yaml

เชื่อมต่อ backend ผ่าน pocketbase_client.dart → final pb = PocketBase('http://127.0.0.1:8090');

2. UI ฝั่ง Flutter

มีหน้า ShopPage แสดง:

Header (ชื่อ PocketBase Shop)

หมวดหมู่สินค้า (Category Chips)

สินค้า (Top Products → PageView)

Reviews (Popular Reviews)

แยกไฟล์ UI เป็น components:

widgets/category_chip.dart

widgets/product_card.dart

widgets/review_card.dart

3. Model

สร้าง Product model (models/product_model.dart)

แปลงจาก PocketBase record → Product.fromRecord(record)

4. เชื่อมต่อกับ PocketBase Collection

Collection ที่ใช้ชื่อ products (บางช่วงคุณใช้ ppp)

ฟิลด์ที่ต้องมีอย่างน้อย:

name (Text)

description (Text)

price (Number)

(optional) image (File)

5. API Rules

เพื่อให้ Flutter อ่าน/เขียนได้:

List Rule: true

View Rule: true

Create Rule: true

6. Seed Script (สร้างข้อมูลสินค้าอัตโนมัติ)

เพิ่มโฟลเดอร์ lib/seed/seed_products.dart

มีฟังก์ชัน seedProductsIfNeeded() → ถ้า collection มีน้อยกว่าจำนวน minCount → จะสุ่มสินค้าใหม่เพิ่มเข้ามา

ใน main.dart เพิ่ม:

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await seedProductsIfNeeded(collection: 'products', minCount: 8, batch: 8);
  runApp(const MyApp());
}

7. Debug

คุณเจอ error ตอนแรก (field ไม่ตรง เช่นใช้ title แต่ใน DB ไม่มี) → แก้เป็น field ที่มีจริง

เช็ก version ของ pocketbase ด้วย .\pocketbase.exe --version (ไม่ใช่ pocketbase version)

ใช้ print('Seed create error: ${e.response}') เพื่อตรวจว่า seed ล้มเหลวเพราะอะไร

8. Git Workflow

คุณเตรียม push ขึ้น GitHub repo: Peerawit321/-TeamBuilder-App

ขั้นตอน:

git checkout -b feature-seed-products

git add .

git commit -m "เพิ่ม seed script สำหรับ products"

git push origin feature-seed-products

จากนั้นเปิด Pull Request บน GitHub

✅ ผลลัพธ์ปัจจุบัน

Flutter app สามารถ เชื่อมกับ PocketBase ได้แล้ว

ข้อมูลสินค้า (Products) สามารถ ดึงจาก DB มาแสดงในแอปได้

มีระบบ seed ข้อมูลสินค้าอัตโนมัติ → ทุกครั้งที่รันโปรเจกต์ จะสุ่มข้อมูลใหม่เข้า collection

คุณเตรียมอัปโหลดงานเข้า GitHub โดยสร้าง branch ใหม่และเปิด PR