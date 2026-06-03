import 'package:flutter/material.dart';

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
    this.imageUrl,
  });

  String get initials => name.split(' ').take(2).map((w) => w[0]).join();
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
}

class TradeEvent {
  final String id;
  final String name;
  final String date;
  final String location;
  final int vendorCount;
  final bool isLive;

  const TradeEvent({required this.id, required this.name, required this.date, required this.location, required this.vendorCount, required this.isLive});
}

class Order {
  final String id;
  final String vendorName;
  final List<String> items;
  final int total;
  final String status;
  final String deliveryMethod;
  final String date;

  const Order({required this.id, required this.vendorName, required this.items, required this.total, required this.status, required this.deliveryMethod, required this.date});

  String get formattedTotal => '₦${total.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
}

// ─── Vendors ─────────────────────────────────────────────────────────────────

final mockVendors = <Vendor>[
  Vendor(
    id: 'v1', name: 'Zara Eats', category: 'Food & Drinks', gradientIndex: 0,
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
  TradeEvent(id: 'e1', name: 'UNILAG Spring Trade Fair 2026', date: 'Jun 15, 2026', location: 'UNILAG Main Campus · Faculty Square', vendorCount: 38, isLive: true),
  TradeEvent(id: 'e2', name: 'LASU Commerce Week', date: 'Jul 3, 2026', location: 'LASU Main Gate Area', vendorCount: 24, isLive: false),
  TradeEvent(id: 'e3', name: 'OAU Student Expo', date: 'Jul 18, 2026', location: 'OAU Campus Gate', vendorCount: 31, isLive: false),
];

final mockOrders = <Order>[
  Order(id: '#CTF-2847', vendorName: 'Zara Eats', items: ['Jollof Rice + Chicken', 'Chapman Cocktail'], total: 3700, status: 'Confirmed', deliveryMethod: 'Campus Delivery', date: 'Jun 1, 2026'),
  Order(id: '#CTF-2841', vendorName: 'Lagos Fashion Co.', items: ['Eko Hoodie'], total: 12000, status: 'Ready', deliveryMethod: 'Trade Fair Pickup', date: 'May 30, 2026'),
  Order(id: '#CTF-2819', vendorName: 'TechHub Gadgets', items: ['Power Bank 20000mAh', 'USB-C Cable 1m'], total: 9700, status: 'Delivered', deliveryMethod: 'Campus Delivery', date: 'May 22, 2026'),
  Order(id: '#CTF-2803', vendorName: 'Wellness by Ada', items: ['Glow Facial Oil', 'Black Soap Body Wash'], total: 7300, status: 'Delivered', deliveryMethod: 'Courier', date: 'May 15, 2026'),
];

final savedVendors = [mockVendors[0], mockVendors[1], mockVendors[3]];

const categories = ['All', 'Food & Drinks', 'Fashion', 'Tech', 'Health & Beauty', 'Arts & Crafts', 'Services'];
