import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../SupplierProvider/sales_provider.dart';

class SalesScreen extends ConsumerStatefulWidget {
  const SalesScreen({super.key});

  @override
  ConsumerState<SalesScreen> createState() => _SalesScreenState();
}

class _SalesScreenState extends ConsumerState<SalesScreen> {
  final TextEditingController productIdController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController unitsPerPackController =
  TextEditingController(text: '12');
  final TextEditingController priceController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

  String unitType = 'pack';
  String priceType = 'per_pack';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();

    searchController.addListener(() {
      setState(() {
        searchQuery = searchController.text.trim().toLowerCase();
      });
    });

    Future.microtask(() {
      ref.read(salesProvider.notifier).fetchSales(showLoader: true);
    });
  }

  @override
  void dispose() {
    productIdController.dispose();
    quantityController.dispose();
    unitsPerPackController.dispose();
    priceController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> addSale() async {
    final String productIdText = productIdController.text.trim();
    final String quantityText = quantityController.text.trim();
    final String unitsPerPackText = unitsPerPackController.text.trim();
    final String priceText = priceController.text.trim();

    if (productIdText.isEmpty ||
        quantityText.isEmpty ||
        unitsPerPackText.isEmpty ||
        priceText.isEmpty) {
      _showSnack(
        'Please fill all fields',
        backgroundColor: const Color(0xFF1A1A2E),
      );
      return;
    }

    final int? productId = int.tryParse(productIdText);
    final int? quantity = int.tryParse(quantityText);
    final int? unitsPerPack = int.tryParse(unitsPerPackText);
    final double? price = double.tryParse(priceText);

    if (productId == null || productId <= 0) {
      _showSnack(
        'Product ID must be valid',
        backgroundColor: Colors.red,
      );
      return;
    }

    if (quantity == null || quantity <= 0) {
      _showSnack(
        'Quantity must be valid',
        backgroundColor: Colors.red,
      );
      return;
    }

    if (unitsPerPack == null || unitsPerPack <= 0) {
      _showSnack(
        'Units per pack must be valid',
        backgroundColor: Colors.red,
      );
      return;
    }

    if (price == null || price <= 0) {
      _showSnack(
        'Price must be valid',
        backgroundColor: Colors.red,
      );
      return;
    }

    final res = await ref.read(salesProvider.notifier).addSale({
      "product_id": productId,
      "quantity": quantity,
      "unit_type": unitType,
      "units_per_pack": unitsPerPack,
      "price_type": priceType,
      "price": price,
    });

    if (!mounted) return;

    if (res["success"] == true) {
      Navigator.pop(context);
      _showSnack(
        'Sale added successfully',
        backgroundColor: const Color(0xFF0F6E56),
        icon: Icons.check_circle_rounded,
      );
    } else {
      _showSnack(
        res["message"]?.toString() ?? 'Failed to add sale',
        backgroundColor: Colors.red,
      );
    }
  }

  Future<void> refreshSales() async {
    await ref.read(salesProvider.notifier).fetchSales(showLoader: false);
  }

  void openDialog() {
    productIdController.clear();
    quantityController.clear();
    unitsPerPackController.text = '12';
    priceController.clear();
    unitType = 'pack';
    priceType = 'per_pack';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          return AddSaleSheet(
            productIdController: productIdController,
            quantityController: quantityController,
            unitsPerPackController: unitsPerPackController,
            priceController: priceController,
            unitType: unitType,
            priceType: priceType,
            onUnitTypeChanged: (value) {
              setModalState(() => unitType = value);
            },
            onPriceTypeChanged: (value) {
              setModalState(() => priceType = value);
            },
            onSave: addSale,
          );
        },
      ),
    );
  }

  void _showSnack(
      String message, {
        required Color backgroundColor,
        IconData? icon,
      }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
            ],
            Expanded(child: Text(message)),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: backgroundColor,
      ),
    );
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

  String getInitials(String name) {
    final parts = name
        .trim()
        .split(' ')
        .where((e) => e.trim().isNotEmpty)
        .toList();

    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();

    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(salesProvider);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> filteredSales = searchQuery.isEmpty
        ? state.sales
        : state.sales.where((item) {
      final product = Map<String, dynamic>.from(item['product'] ?? {});
      final name = (product['name'] ?? '').toString().toLowerCase();
      final company = (product['company_name'] ?? '')
          .toString()
          .toLowerCase();
      final unitTypeValue = (item['unit_type'] ?? '')
          .toString()
          .toLowerCase();
      final priceTypeValue = (item['price_type'] ?? '')
          .toString()
          .toLowerCase();

      return name.contains(searchQuery) ||
          company.contains(searchQuery) ||
          unitTypeValue.contains(searchQuery) ||
          priceTypeValue.contains(searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF0E0E14)
          : const Color(0xFFF5F4F0),
      appBar: AppBar(
        backgroundColor: isDark
            ? const Color(0xFF0E0E14)
            : const Color(0xFFF5F4F0),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        toolbarHeight: 70,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sales',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            if (state.sales.isNotEmpty)
              Text(
                '${state.sales.length} total',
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
                hintText: 'Search by product, company, unit type...',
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
                fillColor: isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : Colors.white,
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
            child: RefreshIndicator(
              onRefresh: refreshSales,
              color: const Color(0xFF534AB7),
              child: Stack(
                children: [
                  if (filteredSales.isEmpty && !state.isLoading)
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
                        : EmptySalesState(isDark: isDark, onAdd: openDialog)
                  else
                    ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: filteredSales.length,
                      itemBuilder: (context, index) {
                        final item = filteredSales[index];
                        final product = Map<String, dynamic>.from(
                          item['product'] ?? {},
                        );
                        final name = (product['name'] ?? '').toString();

                        return SaleCard(
                          item: item,
                          initials: getInitials(name),
                          avatarColor: avatarColor(index),
                          isDark: isDark,
                        );
                      },
                    ),
                  if (state.isLoading)
                    Container(
                      color: (isDark ? Colors.black : Colors.white)
                          .withValues(alpha: 0.6),
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1C1C28)
                                : Colors.white,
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
          ),
        ],
      ),
    );
  }
}

class SaleCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final String initials;
  final Color avatarColor;
  final bool isDark;

  const SaleCard({
    super.key,
    required this.item,
    required this.initials,
    required this.avatarColor,
    required this.isDark,
  });

  String _formatValue(dynamic value) {
    if (value == null) return '0';
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final product = Map<String, dynamic>.from(item['product'] ?? {});
    final String productName = (product['name'] ?? 'Unknown Product').toString();
    final String companyName = (product['company_name'] ?? '').toString();
    final String quantity = _formatValue(item['quantity']);
    final String unitType = _formatValue(item['unit_type']);
    final String pieces = _formatValue(item['quantity_in_pieces']);
    final String sellPrice = _formatValue(item['selling_price_per_unit']);
    final String costPrice = _formatValue(item['cost_price_per_unit']);
    final String totalAmount = _formatValue(item['total_amount']);
    final String totalCost = _formatValue(item['total_cost']);
    final String profit = _formatValue(item['profit']);
    final String currentStock = _formatValue(item['current_stock']);
    final String remainingStock = _formatValue(item['remaining_stock']);
    final String createdAt = _formatValue(item['created_at']);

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
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          productName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F6E56).withValues(
                            alpha: isDark ? 0.22 : 0.12,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Profit ₹$profit',
                          style: const TextStyle(
                            color: Color(0xFF0F6E56),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (companyName.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SaleInfoRow(
                      icon: Icons.business_rounded,
                      text: companyName,
                      isDark: isDark,
                    ),
                  ],
                  const SizedBox(height: 8),
                  SaleInfoRow(
                    icon: Icons.shopping_bag_outlined,
                    text: 'Quantity: $quantity $unitType',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.confirmation_number_outlined,
                    text: 'Quantity in pieces: $pieces',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.currency_rupee_rounded,
                    text: 'Selling price per unit: ₹$sellPrice',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.price_check_rounded,
                    text: 'Cost price per unit: ₹$costPrice',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.account_balance_wallet_outlined,
                    text: 'Total amount: ₹$totalAmount',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.payments_outlined,
                    text: 'Total cost: ₹$totalCost',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.inventory_2_outlined,
                    text: 'Current stock: $currentStock',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.stacked_bar_chart_outlined,
                    text: 'Remaining stock: $remainingStock',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  SaleInfoRow(
                    icon: Icons.calendar_today_outlined,
                    text: 'Created at: $createdAt',
                    isDark: isDark,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SaleInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const SaleInfoRow({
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

class EmptySalesState extends StatelessWidget {
  final bool isDark;
  final VoidCallback onAdd;

  const EmptySalesState({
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
                color: const Color(0xFF534AB7).withValues(
                  alpha: isDark ? 0.2 : 0.1,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.point_of_sale_outlined,
                size: 36,
                color: Color(0xFF534AB7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No sales yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first sale to get started',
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
                  'Add Sale',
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

class AddSaleSheet extends StatelessWidget {
  final TextEditingController productIdController;
  final TextEditingController quantityController;
  final TextEditingController unitsPerPackController;
  final TextEditingController priceController;
  final String unitType;
  final String priceType;
  final ValueChanged<String> onUnitTypeChanged;
  final ValueChanged<String> onPriceTypeChanged;
  final VoidCallback onSave;

  const AddSaleSheet({
    super.key,
    required this.productIdController,
    required this.quantityController,
    required this.unitsPerPackController,
    required this.priceController,
    required this.unitType,
    required this.priceType,
    required this.onUnitTypeChanged,
    required this.onPriceTypeChanged,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1C1C28) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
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
                  color: const Color(0xFF534AB7).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.point_of_sale_rounded,
                  size: 18,
                  color: Color(0xFF534AB7),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Sale',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SaleField(
            controller: productIdController,
            label: 'Product ID',
            hint: 'e.g. 1',
            icon: Icons.tag_rounded,
            isDark: isDark,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          SaleField(
            controller: quantityController,
            label: 'Quantity',
            hint: 'e.g. 2',
            icon: Icons.shopping_bag_outlined,
            isDark: isDark,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          SaleDropdownField(
            value: unitType,
            label: 'Unit Type',
            icon: Icons.category_outlined,
            isDark: isDark,
            items: const ['piece', 'pack'],
            onChanged: (value) {
              if (value != null) onUnitTypeChanged(value);
            },
          ),
          const SizedBox(height: 14),
          SaleField(
            controller: unitsPerPackController,
            label: 'Units Per Pack',
            hint: 'e.g. 12',
            icon: Icons.numbers_rounded,
            isDark: isDark,
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 14),
          SaleDropdownField(
            value: priceType,
            label: 'Price Type',
            icon: Icons.currency_rupee_rounded,
            isDark: isDark,
            items: const ['per_piece', 'per_pack'],
            onChanged: (value) {
              if (value != null) onPriceTypeChanged(value);
            },
          ),
          const SizedBox(height: 14),
          SaleField(
            controller: priceController,
            label: 'Price',
            hint: 'e.g. 180',
            icon: Icons.payments_outlined,
            isDark: isDark,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
                  onTap: onSave,
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF534AB7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Center(
                      child: Text(
                        'Save Sale',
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
    );
  }
}

class SaleField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isDark;
  final TextInputType? keyboardType;

  const SaleField({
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

class SaleDropdownField extends StatelessWidget {
  final String? value;
  final String label;
  final IconData icon;
  final bool isDark;
  final List<String> items;
  final Function(String?) onChanged;

  const SaleDropdownField({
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
        DropdownButtonFormField<String>(
          value: value,
          onChanged: onChanged,
          items: items.map((e) {
            return DropdownMenuItem(value: e, child: Text(e));
          }).toList(),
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
          ),
          dropdownColor: isDark ? const Color(0xFF1C1C28) : Colors.white,
        ),
      ],
    );
  }
}