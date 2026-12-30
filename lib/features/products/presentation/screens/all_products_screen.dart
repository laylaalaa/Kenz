import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/features/products/models/product_model.dart';
import 'package:Kenz/features/products/presentation/screens/product_details.dart';
import 'package:Kenz/view_models/cart_view_model.dart';
import 'package:Kenz/view_models/favourites_view_model.dart';
import 'package:Kenz/widgets/custom_product_item.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AllProductsScreen extends StatelessWidget {
  final String title;
  final List<ProductModel> products;

  const AllProductsScreen({
    super.key,
    required this.title,
    required this.products,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlassAppBar(title: Text(title)),
      body: products.isEmpty
          ? Center(
              child: Text(
                'No products available',
                style: TextStyle(color: Colors.grey.shade600),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Consumer<FavouritesViewModel>(
                builder: (context, favourites, _) {
                  return GridView.builder(
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 15,
                          childAspectRatio: .7,
                          crossAxisCount: 2,
                        ),
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return CustomProductItem(
                        title: product.title,
                        price: product.price.toString(),
                        image: product.image,
                        discountPercentage: product.discountPercentage,
                        isFavorite: favourites.isFavourite(product.id),
                        onFavoriteTap: () =>
                            favourites.toggleFavourite(product),
                        onAddToCart: () {
                          context.read<CartViewModel>().addItem(product);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppLocalizations.of(context)!.added_to_cart,
                              ),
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
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}
