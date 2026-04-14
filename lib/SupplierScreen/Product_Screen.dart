import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../SupplierProvider/Product_Provider.dart';

class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({super.key});

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController defaultUnitTypeController =
      TextEditingController();
  final TextEditingController unitsPerPackController = TextEditingController();
  final TextEditingController searchController = TextEditingController();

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
      ref.read(productProvider.notifier).fetchProducts(showLoader: true);
    });
  }

  @override
  void dispose() {
    nameController.dispose();
    defaultUnitTypeController.dispose();
    unitsPerPackController.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<void> addProduct() async {
    final String name = nameController.text.trim();
    final String defaultUnitType = defaultUnitTypeController.text.trim();
    final String unitsPerPackText = unitsPerPackController.text.trim();

    if (name.isEmpty || defaultUnitType.isEmpty || unitsPerPackText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please fill all fields'),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: const Color(0xFF1A1A2E),
        ),
      );
      return;
    }

    final int? unitsPerPack = int.tryParse(unitsPerPackText);

    if (unitsPerPack == null || unitsPerPack <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Units per pack must be a valid number'),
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

    final res = await ref.read(productProvider.notifier).addProduct({
      "name": name,
      "default_unit_type": defaultUnitType,
      "units_per_pack": unitsPerPack,
    });

    if (!mounted) return;

    if (res["success"] == true) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Product added successfully'),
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
          content: Text(res["message"]?.toString() ?? 'Failed to add product'),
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

  Future<void> deleteProduct(int id) async {
    final res = await ref.read(productProvider.notifier).deleteProduct(id);

    if (!mounted) return;

    Navigator.pop(context);

    if (res["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.delete_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text('Product deleted successfully'),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res["message"]?.toString() ?? 'Failed to delete product',
          ),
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
    nameController.clear();
    defaultUnitTypeController.clear();
    unitsPerPackController.clear();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddProductSheet(
        nameController: nameController,
        defaultUnitTypeController: defaultUnitTypeController,
        unitsPerPackController: unitsPerPackController,
        onSave: addProduct,
      ),
    );
  }

  void showDeleteDialog(Map<String, dynamic> product) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('Delete Product'),
          content: Text(
            'Are you sure you want to delete ${(product['name'] ?? '').toString()}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => deleteProduct(product['id']),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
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
    final state = ref.watch(productProvider);
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> filteredProducts = searchQuery.isEmpty
        ? state.products
        : state.products.where((item) {
            final name = (item['name'] ?? '').toString().toLowerCase();
            final companyName = (item['company_name'] ?? '')
                .toString()
                .toLowerCase();
            final defaultUnitType = (item['default_unit_type'] ?? '')
                .toString()
                .toLowerCase();

            return name.contains(searchQuery) ||
                companyName.contains(searchQuery) ||
                defaultUnitType.contains(searchQuery);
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
              'Products',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.5,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            if (state.products.isNotEmpty)
              Text(
                '${state.products.length} total',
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
                hintText: 'Search by name, company or unit type...',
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
            child: Stack(
              children: [
                if (filteredProducts.isEmpty && !state.isLoading)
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
                      : EmptyProductState(isDark: isDark, onAdd: openDialog)
                else
                  ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filteredProducts.length,
                    itemBuilder: (context, index) {
                      final item = filteredProducts[index];
                      final name = (item['name'] ?? '').toString();

                      return ProductCard(
                        item: item,
                        initials: getInitials(name),
                        avatarColor: avatarColor(index),
                        isDark: isDark,
                        onDelete: () => showDeleteDialog(item),
                      );
                    },
                  ),
                if (state.isLoading)
                  Container(
                    color: (isDark ? Colors.black : Colors.white).withValues(
                      alpha: 0.6,
                    ),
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
        ],
      ),
    );
  }
}

class ProductCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final String initials;
  final VoidCallback onDelete;
  final Color avatarColor;
  final bool isDark;

  const ProductCard({
    super.key,
    required this.item,
    required this.initials,
    required this.onDelete,
    required this.avatarColor,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final String companyName = (item['company_name'] ?? '').toString();
    final String baseUnit = (item['base_unit'] ?? '').toString();
    final String defaultUnitType = (item['default_unit_type'] ?? '').toString();
    final String unitsPerPack = (item['units_per_pack'] ?? '').toString();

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
                    (item['name'] ?? '').toString(),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.2,
                      color: isDark ? Colors.white : const Color(0xFF1A1A2E),
                    ),
                  ),
                  if (companyName.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ProductInfoRow(
                      icon: Icons.business_rounded,
                      text: companyName,
                      isDark: isDark,
                    ),
                  ],
                  const SizedBox(height: 8),
                  ProductInfoRow(
                    icon: Icons.straighten_rounded,
                    text: "Base unit: $baseUnit",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  ProductInfoRow(
                    icon: Icons.inventory_2_rounded,
                    text: "Default unit: $defaultUnitType",
                    isDark: isDark,
                  ),
                  const SizedBox(height: 5),
                  ProductInfoRow(
                    icon: Icons.numbers_rounded,
                    text: "Units per pack: $unitsPerPack",
                    isDark: isDark,
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.red.withValues(alpha: 0.18)
                      : Colors.red.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.delete_rounded,
                  size: 18,
                  color: isDark ? Colors.red.shade300 : Colors.red,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductInfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const ProductInfoRow({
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

class EmptyProductState extends StatelessWidget {
  final bool isDark;
  final VoidCallback onAdd;

  const EmptyProductState({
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
                color: const Color(
                  0xFF534AB7,
                ).withValues(alpha: isDark ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.inventory_2_outlined,
                size: 36,
                color: Color(0xFF534AB7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No products yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.3,
                color: isDark ? Colors.white : const Color(0xFF1A1A2E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first product to get started',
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
                  'Add Product',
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

class AddProductSheet extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController defaultUnitTypeController;
  final TextEditingController unitsPerPackController;
  final VoidCallback onSave;

  const AddProductSheet({
    super.key,
    required this.nameController,
    required this.defaultUnitTypeController,
    required this.unitsPerPackController,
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
                  Icons.inventory_2_rounded,
                  size: 18,
                  color: Color(0xFF534AB7),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Add Product',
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
          ProductField(
            controller: nameController,
            label: 'Product Name',
            hint: 'e.g. Pen',
            icon: Icons.inventory_2_outlined,
            isDark: isDark,
          ),
          const SizedBox(height: 14),
          ProductDropdownField(
            value: defaultUnitTypeController.text.isEmpty
                ? "piece"
                : defaultUnitTypeController.text,
            label: 'Default Unit Type',
            icon: Icons.category_outlined,
            isDark: isDark,
            items: const ["piece", "dozen", "box", "pack", "bundle"],
            onChanged: (value) {
              defaultUnitTypeController.text = value ?? '';
            },
          ),
          const SizedBox(height: 14),
          ProductField(
            controller: unitsPerPackController,
            label: 'Units Per Pack',
            hint: 'e.g. 12',
            icon: Icons.numbers_rounded,
            isDark: isDark,
            keyboardType: TextInputType.number,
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
                        'Save Product',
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

class ProductField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final bool isDark;
  final TextInputType? keyboardType;

  const ProductField({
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

class ProductDropdownField extends StatelessWidget {
  final String? value;
  final String label;
  final IconData icon;
  final bool isDark;
  final List<String> items;
  final Function(String?) onChanged;

  const ProductDropdownField({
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
                ? Colors.white.withOpacity(0.5)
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
                  ? Colors.white.withOpacity(0.3)
                  : const Color(0xFF888780),
            ),
            filled: true,
            fillColor: isDark
                ? Colors.white.withOpacity(0.05)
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
