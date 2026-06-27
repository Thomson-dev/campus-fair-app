import 'package:flutter/material.dart';

// ─── Models ───────────────────────────────────────────────────────────────────

class Vendor {
  final String id;
  final String name;
  final String category;
  final String tagline;
  final String description;
  final List<String> deliveryMethods;
  final double rating;
  final int ratingCount;
  final int savedCount;
  final List<Product> products;
  final int gradientIndex;
  final String? imageUrl;
  final String vendorCode;

  const Vendor({
    required this.id,
    required this.name,
    required this.category,
    required this.tagline,
    required this.description,
    required this.deliveryMethods,
    required this.rating,
    required this.ratingCount,
    required this.savedCount,
    required this.products,
    required this.gradientIndex,
    required this.vendorCode,
    this.imageUrl,
  });

  String get initials => name.split(' ').take(2).map((w) => w[0]).join();

  factory Vendor.fromJson(Map<String, dynamic> j) {
    final cat = j['category'] as String? ?? 'Other';
    return Vendor(
      id:              (j['_id'] ?? j['id'] ?? '').toString(),
      name:            j['businessName'] as String? ?? '',
      category:        cat,
      tagline:         j['tagline'] as String? ?? '',
      description:     j['description'] as String? ?? '',
      vendorCode:      j['vendorCode'] as String? ?? '',
      imageUrl:        (j['photo'] as Map<String, dynamic>?)?['url'] as String?,
      deliveryMethods: (() {
        final list = (j['deliveryMethods'] as List<dynamic>? ?? [])
            .map((m) => (m as Map<String, dynamic>)['name'] as String)
            .toList();
        return list.isEmpty ? ['Trade Fair Pickup'] : list;
      })(),
      rating:          (j['rating'] as num?)?.toDouble() ?? 0.0,
      ratingCount:     j['ratingCount'] as int? ?? 0,
      savedCount:      j['saveCount'] as int? ?? 0,
      products:        [],
      gradientIndex:   _gradientIndex(cat),
    );
  }

  static int _gradientIndex(String cat) {
    const m = {'Food & Drinks': 0, 'Fashion': 1, 'Tech & Gadgets': 2, 'Health & Beauty': 3, 'Arts & Crafts': 4};
    return m[cat] ?? 0;
  }
}

class Product {
  final String id;
  final String name;
  final int price;
  final String description;
  final bool available;
  final IconData icon;
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.available,
    required this.icon,
    this.imageUrl,
  });

  String get formattedPrice => '₦${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id:          j['_id'] as String,
    name:        j['name'] as String,
    price:       (j['price'] as num).toInt(),
    description: j['description'] as String? ?? '',
    available:   j['available'] as bool? ?? true,
    icon:        Icons.shopping_bag_rounded,
    imageUrl:    j['imageUrl'] as String?,
  );
}

class TradeEvent {
  final String id;
  final String name;
  final String date;
  final String location;
  final int vendorCount;
  final bool isLive;
  final String organizer;
  final int savesAtEvent;
  final int ordersAtEvent;
  final String status; // Upcoming, Active, Past

  const TradeEvent({
    required this.id,
    required this.name,
    required this.date,
    required this.location,
    required this.vendorCount,
    required this.isLive,
    this.organizer = 'UNILAG Student Union',
    this.savesAtEvent = 0,
    this.ordersAtEvent = 0,
    this.status = 'Upcoming',
  });

  factory TradeEvent.fromJson(Map<String, dynamic> j) {
    final raw = j['date'] as String? ?? '';
    final dt  = raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;
    const mo  = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final dateStr    = dt != null ? '${mo[dt.month - 1]} ${dt.day}, ${dt.year}' : '';
    final statusRaw  = j['status'] as String? ?? 'upcoming';
    final statusDisp = statusRaw[0].toUpperCase() + statusRaw.substring(1);
    final vendorList = j['vendors'] as List<dynamic>?;
    return TradeEvent(
      id:           (j['_id'] ?? j['id'] ?? '').toString(),
      name:         j['name']     as String? ?? '',
      date:         dateStr,
      location:     j['location'] as String? ?? '',
      vendorCount:  vendorList?.length ?? 0,
      isLive:       j['isLive']   as bool?   ?? false,
      status:       statusDisp,
    );
  }
}

class OrderItem {
  final String name;
  final int price;
  final int qty;
  const OrderItem({required this.name, required this.price, this.qty = 1});
  int get subtotal => price * qty;
  String get formattedPrice => '₦${price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  String get formattedSubtotal => '₦${subtotal.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    name:  j['productName'] as String,
    price: (j['price'] as num).toInt(),
    qty:   j['quantity'] as int? ?? 1,
  );
}

class Order {
  final String id;
  // Human-readable order number (e.g. "ORD-151A") shown to users.
  // `id` itself must stay the real backend _id, since every order API call keys off it.
  final String orderId;
  final String vendorName;
  final List<OrderItem> lineItems;
  final int total;
  final String status;
  final String deliveryMethod;
  final String date;
  final String studentName;
  final String studentPhone;
  final String? deliveryAddress;
  final String? rejectionReason;
  final String? disputeReason;
  final DateTime? createdAt;
  // Keys match display status names ('Pending', 'Confirmed', etc.)
  final Map<String, String> timeline;

  const Order({
    required this.id,
    this.orderId = '',
    required this.vendorName,
    required this.lineItems,
    required this.total,
    required this.status,
    required this.deliveryMethod,
    required this.date,
    this.studentName = 'Amara Obi',
    this.studentPhone = '08012345678',
    this.deliveryAddress,
    this.rejectionReason,
    this.disputeReason,
    this.createdAt,
    this.timeline = const {},
  });

  // Falls back to `id` for the static mock fixtures, which store their display string in `id`.
  String get displayId => orderId.isNotEmpty ? orderId : id;

  List<String> get items => lineItems.map((i) => i.name).toList();
  String get formattedTotal => '₦${total.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
  String get itemSummary => lineItems.length == 1 ? '1 item' : '${lineItems.length} items';

  factory Order.fromJson(Map<String, dynamic> j) {
    final v = j['vendor'];
    final vendorName = v is Map ? (v['businessName'] as String? ?? 'Vendor') : 'Vendor';
    final items = (j['items'] as List<dynamic>? ?? [])
        .map((i) => OrderItem.fromJson(i as Map<String, dynamic>))
        .toList();
    final raw = j['createdAt'] as String? ?? '';
    final dt  = raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;
    const mo  = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final dateStr = dt != null ? '${mo[dt.month - 1]} ${dt.day}, ${dt.year}' : '';

    return Order(
      id:               (j['_id'] ?? '').toString(),
      orderId:          j['orderId'] as String? ?? '',
      vendorName:       vendorName,
      lineItems:        items,
      total:            (j['totalAmount'] as num).toInt(),
      status:           _mapStatus(j['status'] as String? ?? 'pending'),
      deliveryMethod:   _mapDelivery(j['deliveryMethod'] as String? ?? ''),
      date:             dateStr,
      studentName:      j['studentName'] as String? ?? '',
      studentPhone:     j['studentPhone'] as String? ?? '',
      deliveryAddress:  j['deliveryAddress'] as String?,
      rejectionReason:  j['rejectionReason'] as String?,
      disputeReason:    j['disputeReason'] as String?,
      createdAt:        dt,
      timeline:         _buildTimeline(j),
    );
  }

  // Handles both the real backend format (statusHistory array) and legacy mock format (timeline map).
  static Map<String, String> _buildTimeline(Map<String, dynamic> j) {
    final history = j['statusHistory'] as List<dynamic>?;
    if (history != null && history.isNotEmpty) {
      final result = <String, String>{};
      for (final event in history) {
        final e = event as Map<String, dynamic>;
        final status = e['status'] as String? ?? '';
        final ts = e['timestamp'] as String? ?? '';
        final dt = DateTime.tryParse(ts)?.toLocal();
        if (dt == null) continue;
        const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
        final h = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
        final ampm = dt.hour < 12 ? 'AM' : 'PM';
        final min = dt.minute.toString().padLeft(2, '0');
        result[_mapStatus(status)] = '${mo[dt.month-1]} ${dt.day}, $h:$min $ampm';
      }
      return result;
    }
    return _parseTimeline(j['timeline'] as Map<String, dynamic>?);
  }

  static Map<String, String> _parseTimeline(Map<String, dynamic>? raw) {
    if (raw == null) return {};
    final result = <String, String>{};
    raw.forEach((key, val) {
      if (val is! String) return;
      final dt = DateTime.tryParse(val)?.toLocal();
      if (dt == null) return;
      const mo = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
      final h = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
      final ampm = dt.hour < 12 ? 'AM' : 'PM';
      final min = dt.minute.toString().padLeft(2, '0');
      result[_mapStatus(key)] = '${mo[dt.month-1]} ${dt.day}, $h:$min $ampm';
    });
    return result;
  }

  static String _mapStatus(String s) => switch (s) {
    'pending'   => 'Pending',
    'confirmed' => 'Confirmed',
    'ready'     => 'Ready',
    'delivered' => 'Delivered',
    'rejected'  => 'Rejected',
    'cancelled' => 'Cancelled',
    'disputed'  => 'Disputed',
    'expired'   => 'Expired',
    _           => s,
  };

  static String _mapDelivery(String d) => switch (d) {
    'campus_delivery'   => 'Campus Delivery',
    'trade_fair_pickup' => 'Trade Fair Pickup',
    'courier'           => 'Courier',
    _                   => d,
  };
}

class Announcement {
  final String id;
  final String text;
  final String? imageUrl;
  final String date;
  final int reach;
  final String? vendorId;
  final String? vendorName;
  final String? vendorPhotoUrl;

  const Announcement({
    required this.id, required this.text, this.imageUrl, required this.date, required this.reach,
    this.vendorId, this.vendorName, this.vendorPhotoUrl,
  });

  factory Announcement.fromJson(Map<String, dynamic> j) {
    final raw = j['createdAt'] as String? ?? '';
    final dt  = raw.isNotEmpty ? DateTime.tryParse(raw)?.toLocal() : null;
    const mo  = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    final dateStr = dt != null ? '${mo[dt.month - 1]} ${dt.day}, ${dt.year}' : '';
    final vendor = j['vendor'];
    final vendorMap = vendor is Map<String, dynamic> ? vendor : null;
    return Announcement(
      id:             (j['_id'] ?? j['id'] ?? '').toString(),
      text:           j['text'] as String? ?? '',
      imageUrl:       j['imageUrl'] as String?,
      date:           dateStr,
      reach:          j['reach'] as int? ?? 0,
      vendorId:       vendorMap != null ? (vendorMap['_id'] ?? '').toString() : null,
      vendorName:     vendorMap?['businessName'] as String?,
      vendorPhotoUrl: (vendorMap?['photo'] as Map<String, dynamic>?)?['url'] as String?,
    );
  }
}

class Payout {
  final String id;
  final int amount;
  final String date;
  final String status;
  final String orderId;

  const Payout({required this.id, required this.amount, required this.date, required this.status, required this.orderId});

  String get formattedAmount => '₦${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
}

class VendorNotif {
  final String id;
  final String type; // order, save, event, payout, announcement
  final String title;
  final String body;
  final String time;
  final bool read;

  const VendorNotif({required this.id, required this.type, required this.title, required this.body, required this.time, this.read = false});
}

// ─── Vendors ─────────────────────────────────────────────────────────────────

final mockVendors = <Vendor>[
  Vendor(
    id: 'v1', name: 'Zara Eats', category: 'Food & Drinks', gradientIndex: 0,
    vendorCode: 'ZE-4821',
    imageUrl: 'https://picsum.photos/seed/zaraeatsfood/800/500',
    tagline: 'Nigerian street food, elevated.',
    description: 'Authentic Nigerian street food made fresh daily. From smoky jollof rice to crispy small chops — we bring the best of Lagos street food culture right to your doorstep.',
    deliveryMethods: ['Campus Delivery', 'Trade Fair Pickup'],
    rating: 4.8, ratingCount: 214, savedCount: 312,
    products: [
      Product(id: 'p1', name: 'Jollof Rice + Chicken', price: 2500, available: true, icon: Icons.rice_bowl_rounded, description: 'Party jollof with grilled chicken, coleslaw and fried plantain', imageUrl: 'https://picsum.photos/seed/jollofrice/200/200'),
      Product(id: 'p2', name: 'Fried Plantain', price: 800, available: true, icon: Icons.lunch_dining_rounded, description: 'Golden crispy plantain, sweet and perfectly fried', imageUrl: 'https://picsum.photos/seed/friedplantain/200/200'),
      Product(id: 'p3', name: 'Small Chops Platter', price: 3500, available: true, icon: Icons.set_meal_rounded, description: 'Puff puff, samosa, spring rolls, and chicken strips', imageUrl: 'https://picsum.photos/seed/smallchops/200/200'),
      Product(id: 'p4', name: 'Chapman Cocktail', price: 1200, available: true, icon: Icons.local_bar_rounded, description: 'Classic Nigerian chapman with citrus and grenadine', imageUrl: 'https://picsum.photos/seed/chapmandrink/200/200'),
      Product(id: 'p5', name: 'Moi Moi', price: 700, available: false, icon: Icons.fastfood_rounded, description: 'Steamed bean pudding with fish and egg', imageUrl: 'https://picsum.photos/seed/moimoifood/200/200'),
      Product(id: 'p6', name: 'Catfish Pepper Soup', price: 2200, available: true, icon: Icons.soup_kitchen_rounded, description: 'Spicy catfish pepper soup with utazi leaves', imageUrl: 'https://picsum.photos/seed/peppersoupfish/200/200'),
    ],
  ),
  Vendor(
    id: 'v2', name: 'Lagos Fashion Co.', category: 'Fashion', gradientIndex: 1,
    vendorCode: 'LF-2091',
    imageUrl: 'https://picsum.photos/seed/lagosfashion/800/500',
    tagline: 'Streetwear that speaks Lagos.',
    description: 'Local Lagos streetwear brand designing limited-edition pieces inspired by Nigerian culture. Each piece is designed and manufactured locally in Yaba.',
    deliveryMethods: ['Courier', 'Trade Fair Pickup'],
    rating: 4.9, ratingCount: 312, savedCount: 541,
    products: [
      Product(id: 'p7', name: 'Eko Hoodie', price: 12000, available: true, icon: Icons.checkroom_rounded, description: 'Premium heavyweight hoodie with Lagos skyline print', imageUrl: 'https://picsum.photos/seed/hoodies/200/200'),
      Product(id: 'p8', name: 'Campus Tee', price: 5500, available: true, icon: Icons.style_rounded, description: 'Relaxed fit graphic tee — "We Move" edition', imageUrl: 'https://picsum.photos/seed/graphictee/200/200'),
      Product(id: 'p9', name: 'Lagos Cap', price: 3500, available: true, icon: Icons.boy_rounded, description: 'Six-panel embroidered cap, adjustable strap', imageUrl: 'https://picsum.photos/seed/snapbackcap/200/200'),
      Product(id: 'p10', name: 'Ankara Bucket Hat', price: 4000, available: false, icon: Icons.shopping_bag_rounded, description: 'Hand-sewn Ankara print bucket hat, one size', imageUrl: 'https://picsum.photos/seed/buckethat/200/200'),
    ],
  ),
  Vendor(
    id: 'v3', name: 'TechHub Gadgets', category: 'Tech', gradientIndex: 2,
    vendorCode: 'TH-7733',
    imageUrl: 'https://picsum.photos/seed/techgadgetsng/800/500',
    tagline: 'Accessories for the digital campus life.',
    description: 'Premium phone accessories, cables, power banks, and gadgets at student-friendly prices. All products quality-tested with 30-day warranty.',
    deliveryMethods: ['Campus Delivery', 'Courier', 'Trade Fair Pickup'],
    rating: 4.6, ratingCount: 98, savedCount: 189,
    products: [
      Product(id: 'p11', name: 'Power Bank 20000mAh', price: 8500, available: true, icon: Icons.battery_charging_full_rounded, description: 'Fast charging power bank with dual USB and LED display', imageUrl: 'https://picsum.photos/seed/powerbank/200/200'),
      Product(id: 'p12', name: 'Wireless Earbuds', price: 5500, available: true, icon: Icons.headphones_rounded, description: 'True wireless earbuds with 24hr battery and ANC', imageUrl: 'https://picsum.photos/seed/wirelessearbuds/200/200'),
      Product(id: 'p13', name: 'USB-C Cable 1m', price: 1200, available: true, icon: Icons.cable_rounded, description: 'Braided fast-charging USB-C cable', imageUrl: 'https://picsum.photos/seed/usbcable/200/200'),
      Product(id: 'p14', name: 'Magnetic Car Mount', price: 2500, available: true, icon: Icons.phone_android_rounded, description: 'Magnetic car phone mount with 360° rotation', imageUrl: 'https://picsum.photos/seed/carmount/200/200'),
    ],
  ),
  Vendor(
    id: 'v4', name: 'Wellness by Ada', category: 'Health & Beauty', gradientIndex: 3,
    vendorCode: 'WA-5519',
    imageUrl: 'https://picsum.photos/seed/wellnessbeauty/800/500',
    tagline: 'Natural skincare for melanin skin.',
    description: 'Handcrafted organic skincare products made with Nigerian botanicals — shea butter, black soap, turmeric, and more. All natural, all effective.',
    deliveryMethods: ['Campus Delivery', 'Courier'],
    rating: 4.7, ratingCount: 156, savedCount: 267,
    products: [
      Product(id: 'p15', name: 'Glow Facial Oil', price: 4500, available: true, icon: Icons.face_retouching_natural_rounded, description: 'Vitamin C serum with turmeric and rosehip for bright skin', imageUrl: 'https://picsum.photos/seed/facialoil/200/200'),
      Product(id: 'p16', name: 'Black Soap Body Wash', price: 2800, available: true, icon: Icons.water_drop_rounded, description: 'Raw African black soap liquid wash with aloe vera', imageUrl: 'https://picsum.photos/seed/bodywash/200/200'),
      Product(id: 'p17', name: 'Whipped Shea Butter', price: 3000, available: true, icon: Icons.spa_rounded, description: 'Unrefined shea butter whipped with lavender and coconut oil', imageUrl: 'https://picsum.photos/seed/sheabutter/200/200'),
    ],
  ),
  Vendor(
    id: 'v5', name: 'ArtCraft Studio', category: 'Arts & Crafts', gradientIndex: 4,
    vendorCode: 'AC-3306',
    imageUrl: 'https://picsum.photos/seed/artcraftstudio/800/500',
    tagline: 'Handmade with love, made to last.',
    description: 'Handmade jewelry, woven baskets, and bespoke art pieces. Every item is unique — designed by UNILAG fine arts graduates.',
    deliveryMethods: ['Trade Fair Pickup', 'Courier'],
    rating: 4.5, ratingCount: 67, savedCount: 134,
    products: [
      Product(id: 'p18', name: 'Beaded Bracelet Set', price: 3500, available: true, icon: Icons.diamond_rounded, description: 'Set of 3 handwoven beaded bracelets — earth tones', imageUrl: 'https://picsum.photos/seed/beadedbracelet/200/200'),
      Product(id: 'p19', name: 'Ankara Earrings', price: 2000, available: true, icon: Icons.auto_awesome_rounded, description: 'Statement Ankara fabric earrings, drop style', imageUrl: 'https://picsum.photos/seed/ankaraearrings/200/200'),
      Product(id: 'p20', name: 'Mini Wall Art Print', price: 5000, available: true, icon: Icons.palette_rounded, description: 'A4 digital art print on quality paper — Afrobeat series', imageUrl: 'https://picsum.photos/seed/wallartprint/200/200'),
    ],
  ),
];

final mockEvents = <TradeEvent>[
  TradeEvent(id: 'e1', name: 'UNILAG Spring Trade Fair 2026', date: 'Jun 15, 2026', location: 'UNILAG Main Campus · Faculty Square', vendorCount: 38, isLive: true, organizer: 'UNILAG Student Union', savesAtEvent: 87, ordersAtEvent: 34, status: 'Active'),
  TradeEvent(id: 'e2', name: 'LASU Commerce Week', date: 'Jul 3, 2026', location: 'LASU Main Gate Area', vendorCount: 24, isLive: false, organizer: 'LASU Commerce Dept.', savesAtEvent: 0, ordersAtEvent: 0, status: 'Upcoming'),
  TradeEvent(id: 'e3', name: 'OAU Student Expo', date: 'Jul 18, 2026', location: 'OAU Campus Gate', vendorCount: 31, isLive: false, organizer: 'OAU Students Guild', savesAtEvent: 0, ordersAtEvent: 0, status: 'Upcoming'),
];

final mockOrders = <Order>[
  Order(
    id: '#ORD-2847', vendorName: 'Zara Eats',
    lineItems: [const OrderItem(name: 'Jollof Rice + Chicken', price: 2500), const OrderItem(name: 'Chapman Cocktail', price: 1200)],
    total: 3700, status: 'Pending', deliveryMethod: 'Campus Delivery', date: 'Jun 4, 2026',
    studentName: 'Amara Obi', studentPhone: '08034561122', deliveryAddress: 'Block D, Moremi Hall, UNILAG',
    timeline: const {'Pending': 'Jun 4, 10:23 AM'},
  ),
  Order(
    id: '#ORD-2841', vendorName: 'Zara Eats',
    lineItems: [const OrderItem(name: 'Small Chops Platter', price: 3500, qty: 2)],
    total: 7000, status: 'Confirmed', deliveryMethod: 'Trade Fair Pickup', date: 'Jun 3, 2026',
    studentName: 'Tunde Badmus', studentPhone: '08099887766',
    timeline: const {'Pending': 'Jun 3, 9:15 AM', 'Confirmed': 'Jun 3, 9:32 AM'},
  ),
  Order(
    id: '#ORD-2819', vendorName: 'Zara Eats',
    lineItems: [const OrderItem(name: 'Catfish Pepper Soup', price: 2200), const OrderItem(name: 'Fried Plantain', price: 800)],
    total: 3000, status: 'Ready', deliveryMethod: 'Campus Delivery', date: 'Jun 2, 2026',
    studentName: 'Ngozi Eze', studentPhone: '07011223344', deliveryAddress: 'Room 14, Biobaku Hall',
    timeline: const {'Pending': 'Jun 2, 2:10 PM', 'Confirmed': 'Jun 2, 2:24 PM', 'Ready': 'Jun 2, 3:05 PM'},
  ),
  Order(
    id: '#ORD-2803', vendorName: 'Zara Eats',
    lineItems: [const OrderItem(name: 'Jollof Rice + Chicken', price: 2500), const OrderItem(name: 'Moi Moi', price: 700)],
    total: 3200, status: 'Delivered', deliveryMethod: 'Campus Delivery', date: 'Jun 1, 2026',
    studentName: 'Chidi Nwankwo', studentPhone: '08155443322', deliveryAddress: 'Jaja Hall, UNILAG',
    timeline: const {'Pending': 'Jun 1, 11:00 AM', 'Confirmed': 'Jun 1, 11:18 AM', 'Ready': 'Jun 1, 12:30 PM', 'Delivered': 'Jun 1, 1:15 PM'},
  ),
  Order(
    id: '#ORD-2791', vendorName: 'Zara Eats',
    lineItems: [const OrderItem(name: 'Small Chops Platter', price: 3500)],
    total: 3500, status: 'Rejected', deliveryMethod: 'Trade Fair Pickup', date: 'May 30, 2026',
    studentName: 'Fatima Abubakar', studentPhone: '08066778899',
    rejectionReason: 'Out of stock',
    timeline: const {'Pending': 'May 30, 4:45 PM', 'Rejected': 'May 30, 5:02 PM'},
  ),
];

final mockAnnouncements = <Announcement>[
  Announcement(id: 'a1', text: '🎉 We\'re at the UNILAG Spring Trade Fair today! Come find us at Booth 12, Faculty Square. First 10 customers get a free Chapman!', date: 'Jun 4, 2026', reach: 312),
  Announcement(id: 'a2', text: 'New menu drop 🍛 Catfish Pepper Soup is back! Limited quantity daily. Order early to avoid disappointment.', date: 'May 28, 2026', reach: 298),
];

final mockPayouts = <Payout>[
  Payout(id: 'pay1', amount: 43240, date: 'Jun 1, 2026', status: 'Completed', orderId: '#ORD-2803'),
  Payout(id: 'pay2', amount: 29440, date: 'May 15, 2026', status: 'Completed', orderId: '#ORD-2791'),
  Payout(id: 'pay3', amount: 18400, date: 'Apr 30, 2026', status: 'Completed', orderId: '#ORD-2644'),
  Payout(id: 'pay4', amount: 6440, date: 'Apr 12, 2026', status: 'Completed', orderId: '#ORD-2581'),
];

final mockVendorNotifs = <VendorNotif>[
  VendorNotif(id: 'n1', type: 'order', title: 'New order received', body: 'Amara Obi placed an order for 2 items — ₦3,700', time: '5 min ago', read: false),
  VendorNotif(id: 'n2', type: 'save', title: 'New student save', body: '3 students saved your business today', time: '1 hr ago', read: false),
  VendorNotif(id: 'n3', type: 'order', title: 'Order reminder', body: '#ORD-2841 has been pending for 12+ hours. Please confirm or reject.', time: '2 hr ago', read: false),
  VendorNotif(id: 'n4', type: 'event', title: 'Added to trade fair', body: 'You\'ve been added to UNILAG Spring Trade Fair 2026 by the organizer.', time: 'Jun 3', read: true),
  VendorNotif(id: 'n5', type: 'payout', title: 'Payout processed', body: '₦43,240 has been sent to your Access Bank account.', time: 'Jun 1', read: true),
  VendorNotif(id: 'n6', type: 'announcement', title: 'Announcement posted', body: 'Your announcement reached 312 students.', time: 'Jun 4', read: true),
];

final savedVendors = [mockVendors[0], mockVendors[1], mockVendors[3]];

const categories = ['All', 'Food & Drinks', 'Fashion', 'Tech & Gadgets', 'Health & Beauty', 'Arts & Crafts', 'Services'];
const vendorCategories = ['Food & Drinks', 'Fashion', 'Tech & Gadgets', 'Health & Beauty', 'Arts & Crafts', 'Services', 'Other'];
