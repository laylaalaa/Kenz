import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/features/products/models/category_group.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/view_models/category/category_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'sub_categories_screen.dart';

class CategoryGroupsScreen extends StatefulWidget {
  const CategoryGroupsScreen({super.key});

  @override
  State<CategoryGroupsScreen> createState() => _CategoryGroupsScreenState();
}

class _CategoryGroupsScreenState extends State<CategoryGroupsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CategoryCubit>().fetchCategories();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    const primaryColor = Color(0xff4E0189);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(
        title: Text(
          strings.categories,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoading || state is CategoryInitial) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          if (state is CategoryError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<CategoryCubit>().fetchCategories();
                    },
                    child: Text(strings.retry),
                  ),
                ],
              ),
            );
          }

          if (state is CategoryLoaded) {
            final groups = buildCategoryGroups(state.categories);

            if (groups.isEmpty) {
              return Center(child: Text(strings.no_categories));
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: groups.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final group = groups[index];
                final name = groupName(strings, group.nameKey);

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SubCategoriesScreen(group: group, groupTitle: name),
                      ),
                    );
                  },
                  child: GlassSurface(
                    padding: const EdgeInsets.all(14),
                    borderRadius: BorderRadius.circular(16),
                    blurIntensity: 12,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${group.categories.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
