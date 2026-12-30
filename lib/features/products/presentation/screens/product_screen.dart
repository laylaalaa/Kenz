import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_cubit.dart';
import 'package:Kenz/features/auth/presentation/screens/cubit/auth_state.dart';
import 'package:Kenz/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:Kenz/features/products/models/category_group.dart';
import 'package:Kenz/features/products/models/product_model.dart';
import 'package:Kenz/features/products/presentation/cubits/products_cubit.dart';
import 'package:Kenz/features/products/presentation/screens/all_products_screen.dart';
import 'package:Kenz/features/products/presentation/screens/product_details.dart';
import 'package:Kenz/features/products/presentation/screens/sub_categories_screen.dart';
import 'package:Kenz/features/products/presentation/states/products_state.dart';
import 'package:Kenz/view_models/cart_view_model.dart';
import 'package:Kenz/view_models/category/category_cubit.dart';
import 'package:Kenz/view_models/favourites_view_model.dart';
import 'package:Kenz/view_models/nav_view_model.dart';
import 'package:Kenz/view_models/notifications_view_model.dart';
import 'package:Kenz/widgets/custom_product_item.dart';
import 'package:Kenz/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const Color _primaryColor = Color(0xff4E0189);
  final PageController _bannerController = PageController();
  int _currentBannerPage = 0;

  static const List<Map<String, String>> _promoBanners = [
    {
      'title': 'Get Winter Discount',
      'discount': '20% Off',
      'subtitle': 'For Children',
    },
    {
      'title': 'Flash Sale Today',
      'discount': 'Up to 30% Off',
      'subtitle': 'Limited Time Deals',
    },
    {
      'title': 'Special Mega Sale',
      'discount': '15% Off',
      'subtitle': 'Best Selling Items',
    },
    {
      'title': 'Weekend Offer',
      'discount': 'Free Delivery',
      'subtitle': 'On Orders Over \$50',
    },
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductCubit>().fetchProducts();
      context.read<CategoryCubit>().fetchCategories();
    });
  }

  @override
  void dispose() {
    _bannerController.dispose();
    super.dispose();
  }

  String _resolveUserName(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is LoginSuccess
        ? authState.userData
        : (authState is RegisterSuccess ? authState.userData : null);

    if (user?['name'] is Map) {
      final first = user!['name']['firstname'] ?? '';
      final last = user['name']['lastname'] ?? '';
      final full = '$first $last'.trim();
      if (full.isNotEmpty) return full;
    } else if (user?['name'] != null && user!['name'].toString().isNotEmpty) {
      return user['name'].toString();
    }
    return AppLocalizations.of(context)!.guest_user;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authCubit = context.watch<AuthCubit>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          color: _primaryColor,
          onRefresh: () async {
            await context.read<ProductCubit>().fetchProducts();
            if (context.mounted) {
              await context.read<CategoryCubit>().fetchCategories();
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Profile Avatar, Greeting, Username, Location & Notification Bell
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () =>
                              Navigator.pushNamed(context, '/edit_profile'),
                          child: Row(
                            children: [
                              UserAvatar(
                                size: 48,
                                imagePath: authCubit.profileImagePath,
                                avatarIndex: authCubit.avatarIndex,
                                borderColor: Colors.grey.shade300,
                                borderWidth: 1.5,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppLocalizations.of(context)!.hello,
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                    Text(
                                      _resolveUserName(context),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    if (authCubit.location != null &&
                                        authCubit.location!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.location_on,
                                            size: 13,
                                            color: _primaryColor,
                                          ),
                                          const SizedBox(width: 3),
                                          Expanded(
                                            child: Text(
                                              authCubit.location!,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: isDark
                                                    ? Colors.grey[400]
                                                    : Colors.grey[700],
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Consumer<NotificationsViewModel>(
                        builder: (context, notificationsVm, _) {
                          final unread = notificationsVm.unreadCount;
                          return GlassSurface(
                            borderRadius: BorderRadius.circular(24),
                            blurIntensity: 12,
                            elevated: false,
                            child: IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const NotificationsScreen(),
                                  ),
                                );
                              },
                              icon: Badge(
                                isLabelVisible: unread > 0,
                                label: Text(
                                  '$unread',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                backgroundColor: Colors.red,
                                child: Icon(
                                  Icons.notifications_rounded,
                                  color: isDark
                                      ? Colors.white
                                      : Colors.grey.shade800,
                                  size: 24,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Search Pill Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GestureDetector(
                    onTap: () => context.read<NavViewModel>().updateIndex(1),
                    child: GlassSurface(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      borderRadius: BorderRadius.circular(26),
                      blurIntensity: 14,
                      elevated: false,
                      child: Row(
                        children: [
                          Icon(
                            Icons.search,
                            color: Colors.grey.shade500,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            AppLocalizations.of(context)!.search_here,
                            style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Discount Banner Carousel
                BlocBuilder<ProductCubit, ProductState>(
                  builder: (context, productState) {
                    final allProducts = productState is ProductLoaded
                        ? productState.products
                        : <ProductModel>[];
                    final saleProducts = [...allProducts]
                      ..sort(
                        (a, b) => b.discountPercentage.compareTo(
                          a.discountPercentage,
                        ),
                      );

                    return Column(
                      children: [
                        SizedBox(
                          height: 156,
                          child: PageView.builder(
                            controller: _bannerController,
                            itemCount: _promoBanners.length,
                            onPageChanged: (index) {
                              setState(() => _currentBannerPage = index);
                            },
                            itemBuilder: (context, index) {
                              final banner = _promoBanners[index];
                              final previewImage = saleProducts.isNotEmpty
                                  ? saleProducts[index % saleProducts.length]
                                        .image
                                  : null;

                              return GestureDetector(
                                onTap: () {
                                  if (saleProducts.isEmpty) return;
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AllProductsScreen(
                                        title: AppLocalizations.of(context)!.best_deals,
                                        products: saleProducts,
                                      ),
                                    ),
                                  );
                                },
                                child: GlassSurface(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  padding: const EdgeInsets.all(18),
                                  borderRadius: BorderRadius.circular(20),
                                  blurIntensity: 18,
                                  opacity: 0.78,
                                  tintColor: const Color(0xff4E0189),
                                  shadows: [
                                    BoxShadow(
                                      color: const Color(
                                        0xff4E0189,
                                      ).withValues(alpha: 0.25),
                                      blurRadius: 12,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              banner['title']!,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              banner['discount']!,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 24,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              banner['subtitle']!,
                                              style: TextStyle(
                                                color: Colors.white.withValues(
                                                  alpha: 0.9,
                                                ),
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            GlassSurface(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 5,
                                                  ),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                              blurIntensity: 10,
                                              opacity: 0.88,
                                              tintColor: Colors.white,
                                              elevated: false,
                                              child: Text(
                                                AppLocalizations.of(context)!.shop_sale,
                                                style: const TextStyle(
                                                  color: _primaryColor,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        width: 100,
                                        height: 110,
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.18,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: previewImage != null
                                            ? ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(16),
                                                child: Image.network(
                                                  previewImage,
                                                  fit: BoxFit.cover,
                                                  errorBuilder: (_, _, _) =>
                                                      const Icon(
                                                        Icons
                                                            .local_offer_outlined,
                                                        color: Colors.white,
                                                        size: 40,
                                                      ),
                                                ),
                                              )
                                            : const Icon(
                                                Icons.local_offer_outlined,
                                                color: Colors.white,
                                                size: 40,
                                              ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(_promoBanners.length, (i) {
                            final active = i == _currentBannerPage;
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: active ? 10 : 8,
                              height: active ? 10 : 8,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: active
                                    ? _primaryColor
                                    : Colors.grey.shade400,
                              ),
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 14),

                // Categories Groups Horizontal Row
                BlocBuilder<CategoryCubit, CategoryState>(
                  builder: (context, state) {
                    if (state is CategoryLoaded) {
                      final strings = AppLocalizations.of(context)!;
                      final groups = buildCategoryGroups(state.categories);

                      return SizedBox(
                        height: 46,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          scrollDirection: Axis.horizontal,
                          itemCount: groups.length + 1,
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: FilterChip(
                                  selected: false,
                                  backgroundColor: isDark
                                      ? const Color(0xff231C33).withValues(
                                          alpha: 0.56,
                                        )
                                      : Colors.white.withValues(alpha: 0.68),
                                  side: BorderSide(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.16)
                                        : Colors.white.withValues(alpha: 0.8),
                                  ),
                                  selectedColor: _primaryColor.withValues(
                                    alpha: 0.15,
                                  ),
                                  checkmarkColor: _primaryColor,
                                  label: Text(strings.all),
                                  onSelected: (_) {
                                    context.read<ProductCubit>().fetchProducts();
                                  },
                                ),
                              );
                            }

                            final group = groups[index - 1];
                            final name = groupName(strings, group.nameKey);

                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              child: FilterChip(
                                selected: false,
                                backgroundColor: isDark
                                    ? const Color(0xff231C33).withValues(
                                        alpha: 0.56,
                                      )
                                    : Colors.white.withValues(alpha: 0.68),
                                side: BorderSide(
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.16)
                                      : Colors.white.withValues(alpha: 0.8),
                                ),
                                selectedColor: _primaryColor.withValues(
                                  alpha: 0.15,
                                ),
                                checkmarkColor: _primaryColor,
                                label: Text(name),
                                onSelected: (_) {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => SubCategoriesScreen(
                                        group: group,
                                        groupTitle: name,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // Products Sections (Featured, Most Popular, Best Sale)
                BlocBuilder<ProductCubit, ProductState>(
                  builder: (context, state) {
                    if (state is ProductLoading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 60),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: _primaryColor,
                          ),
                        ),
                      );
                    }

                    if (state is ProductError) {
                      return Padding(
                        padding: const EdgeInsets.all(24),
                        child: Center(child: Text(state.message)),
                      );
                    }

                    if (state is ProductLoaded) {
                      final products = state.products;
                      if (products.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No products found')),
                        );
                      }

                      final featured = products.take(10).toList();
                      final popular = [...products]
                        ..sort((a, b) => b.rating.compareTo(a.rating));
                      final saleItems = [...products]
                        ..sort(
                          (a, b) => b.discountPercentage.compareTo(
                            a.discountPercentage,
                          ),
                        );

                      return Column(
                        children: [
                          _buildSectionHeader(
                            context,
                            title: AppLocalizations.of(context)!.featured,
                            onSeeAll: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AllProductsScreen(
                                  title: AppLocalizations.of(context)!.featured,
                                  products: products,
                                ),
                              ),
                            ),
                          ),
                          _buildHorizontalProductList(featured),
                          const SizedBox(height: 18),
                          _buildSectionHeader(
                            context,
                            title: AppLocalizations.of(context)!.most_popular,
                            onSeeAll: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AllProductsScreen(
                                  title: AppLocalizations.of(context)!.most_popular,
                                  products: popular,
                                ),
                              ),
                            ),
                          ),
                          _buildHorizontalProductList(
                            popular.take(10).toList(),
                          ),
                          const SizedBox(height: 18),
                          _buildSectionHeader(
                            context,
                            title: AppLocalizations.of(context)!.best_deals,
                            onSeeAll: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AllProductsScreen(
                                  title: AppLocalizations.of(context)!.best_deals,
                                  products: saleItems,
                                ),
                              ),
                            ),
                          ),
                          _buildHorizontalProductList(
                            saleItems.take(10).toList(),
                          ),
                        ],
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required VoidCallback onSeeAll,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          GestureDetector(
            onTap: onSeeAll,
            child: Text(
              AppLocalizations.of(context)!.see_all,
              style: const TextStyle(
                color: _primaryColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalProductList(List<ProductModel> products) {
    return SizedBox(
      height: 220,
      child: Consumer<FavouritesViewModel>(
        builder: (context, favourites, _) {
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final product = products[index];
              return SizedBox(
                width: 152,
                child: CustomProductItem(
                  title: product.title,
                  price: product.price.toStringAsFixed(0),
                  image: product.image,
                  discountPercentage: product.discountPercentage,
                  isFavorite: favourites.isFavourite(product.id),
                  onFavoriteTap: () {
                    final isFavNow = favourites.toggleFavourite(product);
                    if (isFavNow) {
                      context.read<NotificationsViewModel>().addNotification(
                        title: 'Added to Favourites',
                        body: '${product.title} saved to your favourites.',
                      );
                    }
                  },
                  onAddToCart: () {
                    context.read<CartViewModel>().addItem(product);
                    context.read<NotificationsViewModel>().addNotification(
                      title: 'Added to Cart',
                      body: '${product.title} added to your shopping cart.',
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(AppLocalizations.of(context)!.added_to_cart),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ProductDetailsScreen(product: product),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
