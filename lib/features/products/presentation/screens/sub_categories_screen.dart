import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/features/products/models/category_group.dart';
import 'package:flutter/material.dart';

import 'category_products.dart';

class SubCategoriesScreen extends StatelessWidget {
  final CategoryGroup group;
  final String groupTitle;

  const SubCategoriesScreen({
    super.key,
    required this.group,
    required this.groupTitle,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xff4E0189);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(
        title: Text(
          groupTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: group.categories.length,
        itemBuilder: (context, index) {
          final category = group.categories[index];

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        CategoryProductsScreen(category: category),
                  ),
                );
              },
              child: GlassSurface(
                padding: const EdgeInsets.all(14),
                borderRadius: BorderRadius.circular(14),
                blurIntensity: 12,
                elevated: false,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        groupIcon(group.nameKey),
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        category.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_ios,
                      size: 14,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
