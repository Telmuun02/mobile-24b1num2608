# ShopLite

Flutter дээр хийсэн онлайн дэлгүүрийн апп. Оюутны код: 24b1num2608.

## Эцсийн төсөл (v1.0)

Барааг dummyjson.com API-гаас авч, захиалгыг утсанд (SQLite) болон үүлэнд (Cloud Firestore) хадгална.

### Screenshot

| Каталог | Дэлгэрэнгүй | Сагс |
|---|---|---|
| ![](screenshots/catalog.png) | ![](screenshots/detail.png) | ![](screenshots/cart.png) |

| Захиалгын форм | Захиалгын түүх | Харанхуй горим |
|---|---|---|
| ![](screenshots/checkout.png) | ![](screenshots/orders.png) | ![](screenshots/dark.png) |

### Ажиллуулах

```bash
cd shoplite
flutter pub get
flutter run              # emulator / утас
flutter test             # бүх тест
flutter build apk --release --split-per-abi
```

Туршилтын хэрэглэгч (dummyjson.com): **emilys** / **emilyspass**

«Үүлэн бүртгэл» (Firebase)-д апп дотроос и-мэйлээр бүртгүүлнэ.

### Архитектур

```
lib/
├── main.dart, app.dart   # Firebase, SQLite-г эхлүүлж, provider-уудыг холбоно
├── core/                 # router, theme, формын шалгалт, туслах функц
├── models/               # Product, Cart, Order зэрэг өгөгдлийн загвар
├── data/                 # API client ба repository-ууд
│   ├── local/            # SQLite (захиалга), secure storage (токен)
│   └── firebase/         # Firebase Auth, Firestore, FCM
├── providers/            # төлөв (ChangeNotifier)
├── screens/              # дэлгэцүүд
└── widgets/              # дахин ашиглагдах виджет
```

- **Presentation** (screens, widgets, providers): дэлгэц нь provider-ийн төлвийг харуулж, хэрэглэгчийн үйлдлийг provider руу дамжуулна.
- **Domain** (models): Flutter-ээс хамааралгүй өгөгдлийн загвар, тооцоолол.
- **Data** (data, data/local, data/firebase): API, SQLite, Firebase-тэй харьцах код зөвхөн энд байна.

Захиалгыг эхлээд SQLite-д хадгалж, үүлэн бүртгэлээр нэвтэрсэн бол Firestore-ийн `users/{uid}/orders`-д мөн илгээнэ. Хандалтыг `firestore.rules` хязгаарлана.

### Өөрийн тест (test/own/)

| Файл | Төрөл | Юуг шалгадаг вэ |
|---|---|---|
| `validators_test.dart` | unit | И-мэйл, утасны дугаарын зөв ба буруу хэлбэр |
| `cart_order_test.dart` | unit | Нөөцөөс хэтрүүлж сагслах, захиалгын нийт дүн |
| `order_cloud_test.dart` | unit (FakeFirebaseFirestore) | Захиалгыг 2 удаа илгээхэд давхардахгүй |
| `catalog_provider_test.dart` | mocktail | Дараагийн хуудас ачаалах, алдааны төлөв |
| `widgets_test.dart` | widget | «Дахин оролдох» товч, сагсны хоосон ба бараатай төлөв |
| `example_test.dart` | unit | Захиалгын төлвийн дараалал (багшийн жишээ) |

`flutter test test/own/`: 11 тест, бүгд ✓ · `flutter analyze`: No issues found!

### Мэдэгдэж буй дутагдал, цааш хийх зүйл

- Үүлэн бүртгэлээс гарахад дуртай бараа утсанд үлддэг тул дараагийн хэрэглэгчийн жагсаалттай нэгдэнэ.
- Захиалгыг нэг табд цуцлахад нөгөө табын (утас / үүлэн) төлөв өөрчлөгдөхгүй.
- Захиалгын төлөв өөрчлөгдөхөд push автоматаар илгээгдэхгүй, Console-оос гараар илгээнэ.
- Release APK debug түлхүүрээр гарын үсэг зурагдсан.
- Flutter 3.50-д `package:flutter/material.dart` хуучирсан гэж тооцогддог болсон. Лаб 4–6-ын тест мөн үүнийг импортолдог тул шилжүүлээгүй, `analysis_options.yaml`-д `deprecated_member_use` сануулгыг унтраасан.
