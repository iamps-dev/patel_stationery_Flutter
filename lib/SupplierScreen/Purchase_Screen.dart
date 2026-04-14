import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../SupplierProvider/Product_Provider.dart';
import '../SupplierProvider/Purchase_Provider.dart';
import '../SupplierProvider/Supplier_Provider.dart';

class PurchaseScreen extends ConsumerStatefulWidget {
  const PurchaseScreen({super.key});

  @override
  ConsumerState<PurchaseScreen> createState() => _PurchaseScreenState();
}

class _PurchaseScreenState extends ConsumerState<PurchaseScreen> {
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController unitsPerPackController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  String searchQuery = '';

  int? selectedProductId;
  int? selectedSupplierId;
  String selectedUnitType = "piece";
  String selectedPriceType = "per_pack";

  final List<String> unitTypes = const [
    "piece",
    "dozen",
    "box",
    "pack",
    "ream",
    "bundle",
  ];

  final List<String> priceTypes = const [
    "per_piece",
    "per_pack",
  ];

  @override
  void initState() {
    super.initState();

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.trim().toLowerCase();
      });
    });

    Future.microtask(() async {
      await ref.read(productProvider.notifier).fetchProducts(showLoader: true);
      await ref.read(supplierProvider.notifier).fetchSuppliers(showLoader: true);
      await ref.read(purchaseProvider.notifier).fetchPurchases(showLoader: true);
    });
  }

  @override
  void dispose() {
    quantityController.dispose();
    unitsPerPackController.dispose();
    priceController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> addPurchase() async {
    final quantity = int.tryParse(quantityController.text.trim());
    final unitsPerPack = int.tryParse(unitsPerPackController.text.trim());
    final price = double.tryParse(priceController.text.trim());

    if (selectedProductId == null ||
        selectedSupplierId == null ||
        quantity == null ||
        unitsPerPack == null ||
        price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill all fields correctly'),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final res = await ref.read(purchaseProvider.notifier).addPurchase({
      "product_id": selectedProductId,
      "supplier_id": selectedSupplierId,
      "quantity": quantity,
      "unit_type": selectedUnitType,
      "units_per_pack": unitsPerPack,
      "price_type": selectedPriceType,
      "price": price,
    });

    if (!mounted) return;

    if (res["success"] == true) {
      await ref.read(purchaseProvider.notifier).fetchPurchases(showLoader: false);

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Expanded(child: Text('Purchase added successfully')),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: const Color(0xFF0F6E56),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res["message"]?.toString() ?? 'Failed to add purchase'),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void openDialog() {
    quantityController.clear();
    unitsPerPackController.text = "1";
    priceController.clear();
    selectedProductId = null;
    selectedSupplierId = null;
    selectedUnitType = "piece";
    selectedPriceType = "per_pack";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          final products = ref.watch(productProvider).products;
          final suppliers = ref.watch(supplierProvider).suppliers;
          final bool isDark = Theme.of(context).brightness == Brightness.dark;

          return SingleChildScrollView(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1C1C28) : Colors.white,
                borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.fromLTRB(
                24,
                20,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.15)
                            : Colors.black.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFF534AB7)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.shopping_cart_checkout_rounded,
                          size: 18,
                          color: Color(0xFF534AB7),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Add Purchase',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.3,
                          color:
                          isDark ? Colors.white : const Color(0xFF1A1A2E),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  PurchaseDropdownField<int>(
                    value: selectedProductId,
                    label: 'Product',
                    icon: Icons.inventory_2_outlined,
                    isDark: isDark,
                    items: products
                        .map(
                          (e) => DropdownMenuItem<int>(
                        value: e['id'] as int,
                        child: Text((e['name'] ?? '').toString()),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selectedProductId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 14),

                  PurchaseDropdownField<int>(
                    value: selectedSupplierId,
                    label: 'Supplier',
                    icon: Icons.person_outline_rounded,
                    isDark: isDark,
                    items: suppliers
                        .map(
                          (e) => DropdownMenuItem<int>(
                        value: e['id'] as int,
                        child: Text((e['name'] ?? '').toString()),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      setModalState(() {
                        selectedSupplierId = value;
                      });
                    },
                  ),

                  const SizedBox(height: 14),

                  PurchaseField(
                    controller: quantityController,
                    label: 'Quantity',
                    hint: 'e.g. 20',
                    icon: Icons.numbers_rounded,
                    isDark: isDark,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 14),

                  PurchaseDropdownField<String>(
                    value: selectedUnitType,
                    label: 'Unit Type',
                    icon: Icons.category_outlined,
                    isDark: isDark,
                    items: unitTypes
                        .map(
                          (e) => DropdownMenuItem<String>(
                        value: e,
                        child: Text(e),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setModalState(() {
                        selectedUnitType = value;

                        if (value == "piece") {
                          unitsPerPackController.text = "1";
                        } else if (value == "dozen") {
                          unitsPerPackController.text = "12";
                        } else if (value == "ream") {
                          unitsPerPackController.text = "500";
                        }
                      });
                    },
                  ),

                  const SizedBox(height: 14),

                  PurchaseField(
                    controller: unitsPerPackController,
                    label: 'Units Per Pack',
                    hint: 'e.g. 12',
                    icon: Icons.all_inbox_rounded,
                    isDark: isDark,
                    keyboardType: TextInputType.number,
                  ),

                  const SizedBox(height: 14),

                  PurchaseDropdownField<String>(
                    value: selectedPriceType,
                    label: 'Price Type',
                    icon: Icons.payments_outlined,
                    isDark: isDark,
                    items: priceTypes
                        .map(
                          (e) => DropdownMenuItem<String>(
                        value: e,
                        child: Text(e),
                      ),
                    )
                        .toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setModalState(() {
                        selectedPriceType = value;
                      });
                    },
                  ),

                  const SizedBox(height: 14),

                  PurchaseField(
                    controller: priceController,
                    label: 'Price',
                    hint: 'e.g. 120',
                    icon: Icons.currency_rupee_rounded,
                    isDark: isDark,
                    keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.12)
                                    : Colors.black.withValues(alpha: 0.1),
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Center(
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.6)
                                      : const Color(0xFF5F5E5A),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: GestureDetector(
                          onTap: addPurchase,
                          child: Container(
                            height: 50,
                            decoration: BoxDecoration(
                              color: const Color(0xFF534AB7),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Center(
                              child: Text(
                                'Save Purchase',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String getInitials(String name) {
    final parts =
    name.trim().split(' ').where((e) => e.trim().isNotEmpty).toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Color avatarColor(int index) {
    const colors = [
      Color(0xFF534AB7),
      Color(0xFF0F6E56),
      Color(0xFF993C1D),
      Color(0xFF993556),
      Color(0xFF185FA5),
      Color(0xFF3B6D11),
      Color(0xFF854F0B),
    ];
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final purchaseState = ref.watch(purchaseProvider);
    final productState = ref.watch(productProvider);
    final supplierState = ref.watch(supplierProvider);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> filteredPurchases = searchQuery.isEmpty
        ? purchaseState.purchases
        : purchaseState.purchases.where((item) {
      final productName =
      (item['product']?['name'] ?? item['product_name'] ?? '')
          .toString()
          .toLowerCase();

      final supplierName =
      (item['supplier']?['name'] ?? item['supplier_name'] ?? '')
          .toString()
          .toLowerCase();

      final unitType =
      (item['unit_type'] ?? '').toString().toLowerCase();

      return productName.contains(searchQuery) ||
          supplierName.contains(searchQuery) ||
          unitType.contains(searchQuery);
    }).toList();

    final bool isAnyLoading = purchaseState.isLoading ||
        productState.isLoading ||
        supplierState.isLoading;

    return Scaffold(
      backgroundColor:
      isDark ? const Color(0xFF0E0E14) : const Color(0xFFF5F4F0),
      appBar: AppBar(
        backgroundColor:
        isDark ? const Color(0xFF0E0E14) : const Color(0xFFF5F4F0),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Purchases',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            if (purchaseState.purchases.isNotEmpty)
              Text(
                '${purchaseState.purchases.length} total',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.45)
                      : const Color(0xFF888780),
                ),
              ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: GestureDetector(
              onTap: openDialog,
              child: Container(
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF534AB7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, color: Colors.white, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: searchController,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
              decoration: InputDecoration(
                hintText: 'Search by product, supplier or unit type...',
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.25)
                      : const Color(0xFFB4B2A9),
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.35)
                      : const Color(0xFF888780),
                ),
                suffixIcon: searchQuery.isNotEmpty
                    ? GestureDetector(
                  onTap: () => searchController.clear(),
                  child: Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.35)
                        : const Color(0xFF888780),
                  ),
                )
                    : null,
                filled: true,
                fillColor:
                isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.07),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.07),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF534AB7),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                if (filteredPurchases.isEmpty && !isAnyLoading)
                  searchQuery.isNotEmpty
                      ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48,
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.2)
                              : const Color(0xFFB4B2A9),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No results for "$searchQuery"',
                          style: TextStyle(
                            fontSize: 15,
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.4)
                                : const Color(0xFF888780),
                          ),
                        ),
                      ],
                    ),
                  )
                      : EmptyPurchaseState(isDark: isDark, onAdd: openDialog)
                else
                  ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filteredPurchases.length,
                    itemBuilder: (context, index) {
                      final item = filteredPurchases[index];
                      final name =
                      (item['product']?['name'] ??
                          item['product_name'] ??
                          'Purchase')
                          .toString();

                      return PurchaseCard(
                        item: item,
                        initials: getInitials(name),
                        avatarColor: avatarColor(index),
                        isDark: isDark,
                      );
                    },
                  ),
                if (isAnyLoading)
                  Container(
                    color: (isDark ? Colors.black : Colors.white)
                        .withValues(alpha: 0.6),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1C1C28) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: const CircularProgressIndicator(
                          color: Color(0xFF534AB7),
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class PurchaseCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final String initials;
  final Color avatarColor;
  final bool isDark;

  const PurchaseCard({
    super.key,
    required this.item,
    required this.initials,
    required this.avatarColor,
    required this.isDark,
  });

  String _formatNumber(dynamic value) {
    if (value == null) return '0';
    if (value is int) return value.toString();
    if (value is double) {
      if (value == value.roundToDouble()) {
        return value.toInt().toString();
      }
      return value.toString();
    }

    final parsed = double.tryParse(value.toString());
    if (parsed == null) return value.toString();

    if (parsed == parsed.roundToDouble()) {
      return parsed.toInt().toString();
    }
    return parsed.toString();
  }

  @override
  Widget build(BuildContext context) {
    final productName =
    (item['product']?['name'] ?? item['product_name'] ?? 'N/A').toString();

    final supplierName =
    (item['supplier']?['name'] ?? item['supplier_name'] ?? 'N/A').toString();

    final quantity = _formatNumber(item['quantity']);
    final unitType = (item['unit_type'] ?? 'N/A').toString();
    final unitsPerPack = _formatNumber(item['units_per_pack']);
    final quantityInPieces = _formatNumber(item['quantity_in_pieces']);
    final priceType = (item['price_type'] ?? 'N/A').toString();
    final purchasePricePerUnit = _formatNumber(item['purchase_price_per_unit']);
    final totalPrice = _formatNumber(item['total_price']);
    final currentStock = _formatNumber(item['current_stock']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C28) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.07)
              : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: avatarColor.withValues(alpha: isDark ? 0.25 : 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Center(
                child: Text(
                  initials,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: avatarColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                    ),
                  ),
                  const SizedBox(height: 8),
                  PurchaseInfoRow(
                    icon: Icons.person_outline_rounded,
                    text: supplierName,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  PurchaseInfoRow(
                    icon: Icons.shopping_bag_outlined,
                    text: "Qty: $quantity $unitType",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  PurchaseInfoRow(
                    icon: Icons.all_inbox_rounded,
                    text: "Units/Pack: $unitsPerPack",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  PurchaseInfoRow(
                    icon: Icons.inventory_2_outlined,
                    text: "Total Pieces: $quantityInPieces",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  PurchaseInfoRow(
                    icon: Icons.inventory_outlined,
                    text: "Current Stock: $currentStock",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  PurchaseInfoRow(
                    icon: Icons.payments_outlined,
                    text: "Unit Price: ₹$purchasePricePerUnit ($priceType)",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  PurchaseInfoRow(
                    icon: Icons.receipt_long_outlined,
                    text: "Total Price: ₹$totalPrice",
                    isDark: isDark,
                  ),
                ],              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PurchaseInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const PurchaseInfoRow({
    super.key,
    required this.icon,
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 13,
          color: isDark
              ? Colors.white.withValues(alpha: 0.35)
              : const Color(0xFF888780),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.55)
                  : const Color(0xFF5F5E5A),
            ),
          ),
        ),
      ],
    );
  }
}

class EmptyPurchaseState extends StatelessWidget {
  final bool isDark;
  final VoidCallback onAdd;

  const EmptyPurchaseState({
    super.key,
    required this.isDark,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color:
                const Color(0xFF534AB7).withValues(alpha: isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 36,
                color: Color(0xFF534AB7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No purchases yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first purchase entry to get started',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? Colors.white.withValues(alpha: 0.45)
                    : const Color(0xFF888780),
              ),
            ),
            const SizedBox(height: 28),
            GestureDetector(
              onTap: onAdd,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF534AB7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Add Purchase',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PurchaseField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isDark;
  final TextInputType? keyboardType;

  const PurchaseField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    required this.isDark,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: isDark
                ? Colors.white.withValues(alpha: 0.5)
                : const Color(0xFF888780),
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: TextStyle(
            fontSize: 15,
            color: isDark ? Colors.white : const Color(0xFF1A1A2E),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.25)
                  : const Color(0xFFB4B2A9),
              fontSize: 15,
            ),
            prefixIcon: Icon(
              icon,
              size: 18,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.3)
                  : const Color(0xFF888780),
            ),
            filled: true,
            fillColor: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFF5F4F0),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF534AB7),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PurchaseDropdownField<T> extends StatelessWidget {
  final T? value;
  final String label;
  final IconData icon;
  final bool isDark;
  final List<DropdownMenuItem<T>> items;
  final void Function(T?) onChanged;

  const PurchaseDropdownField({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.isDark,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.4,
            color: isDark
                ? Colors.white.withValues(alpha: 0.5)
                : const Color(0xFF888780),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          value: value,
          onChanged: onChanged,
          items: items,
          isExpanded: true,
          dropdownColor: isDark ? const Color(0xFF1C1C28) : Colors.white,
          style: TextStyle(
            fontSize: 15,
            color: isDark ? Colors.white : const Color(0xFF1A1A2E),
          ),
          decoration: InputDecoration(
            prefixIcon: Icon(
              icon,
              size: 18,
              color: isDark
                  ? Colors.white.withValues(alpha: 0.3)
                  : const Color(0xFF888780),
            ),
            filled: true,
            fillColor: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFF5F4F0),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF534AB7),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}