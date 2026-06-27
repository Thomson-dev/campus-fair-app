import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/vendor_data_controller.dart';
import '../../core/colors.dart';
import 'dashboard_tab.dart';
import 'vendor_orders_tab.dart';
import 'catalog_tab.dart';
import 'vendor_profile_tab.dart';

class VendorShell extends StatefulWidget {
  const VendorShell({super.key});

  @override
  State<VendorShell> createState() => _VendorShellState();
}

class _VendorShellState extends State<VendorShell> {
  int _index = 0;
  Worker? _tabWorker;

  final _tabs = const [DashboardTab(), VendorOrdersTab(), CatalogTab(), VendorProfileTab()];

  @override
  void initState() {
    super.initState();
    final ctrl = Get.find<VendorDataController>();
    _tabWorker = ever<int?>(ctrl.pendingTabIndex, (i) {
      if (i == null) return;
      ctrl.pendingTabIndex.value = null;
      setState(() => _index = i);
    });
  }

  @override
  void dispose() {
    _tabWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.border, width: 0.5))),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard_rounded), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long_rounded), label: 'Orders'),
            BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), activeIcon: Icon(Icons.inventory_2_rounded), label: 'Catalog'),
            BottomNavigationBarItem(icon: Icon(Icons.store_outlined), activeIcon: Icon(Icons.store_rounded), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
