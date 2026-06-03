import 'package:get/get.dart';
import '../data/mock_data.dart';

class CartItem {
  final Product product;
  int quantity;
  CartItem({required this.product, this.quantity = 1});
}

class CartController extends GetxController {
  final items = <CartItem>[].obs;
  final vendorId = Rxn<String>();

  int get count => items.fold(0, (s, i) => s + i.quantity);
  int get subtotal => items.fold(0, (s, i) => s + i.product.price * i.quantity);
  bool get isEmpty => items.isEmpty;

  void add(Product product, String vId) {
    if (vendorId.value != null && vendorId.value != vId) clear();
    vendorId.value = vId;
    final idx = items.indexWhere((i) => i.product.id == product.id);
    if (idx >= 0) {
      items[idx].quantity++;
      items.refresh();
    } else {
      items.add(CartItem(product: product));
    }
  }

  void decrement(String productId) {
    final idx = items.indexWhere((i) => i.product.id == productId);
    if (idx >= 0) {
      if (items[idx].quantity > 1) {
        items[idx].quantity--;
        items.refresh();
      } else {
        items.removeAt(idx);
      }
    }
    if (items.isEmpty) vendorId.value = null;
  }

  void clear() {
    items.clear();
    vendorId.value = null;
  }

  int quantityFor(String productId) {
    final idx = items.indexWhere((i) => i.product.id == productId);
    return idx >= 0 ? items[idx].quantity : 0;
  }

  static String fmt(int amount) =>
      '₦${amount.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')}';
}
