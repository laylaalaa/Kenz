import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:Kenz/l10n/app_localizations.dart';
import 'package:Kenz/features/products/presentation/screens/product_details.dart';
import 'package:Kenz/view_models/cart_view_model.dart';
import 'package:Kenz/view_models/favourites_view_model.dart';
import 'package:Kenz/widgets/custom_product_item.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlassAppBar(title: Text(AppLocalizations.of(context)!.favourites)),
      body: Consumer<FavouritesViewModel>(
        builder: (context, favourites, child) {
          if (favourites.items.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 72,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      AppLocalizations.of(context)!.no_favourites,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      AppLocalizations.of(context)!.no_favourites_hint,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ],
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: GridView.builder(
              itemCount: favourites.items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisSpacing: 10,
                mainAxisSpacing: 15,
                childAspectRatio: .7,
                crossAxisCount: 2,
              ),
              itemBuilder: (context, index) {
                final product = favourites.items[index];
                return CustomProductItem(
                  title: product.title,
                  price: product.price.toString(),
                  image: product.image,
                  discountPercentage: product.discountPercentage,
                  isFavorite: true,
                  onFavoriteTap: () => favourites.toggleFavourite(product),
                  onAddToCart: () {
                    context.read<CartViewModel>().addItem(product);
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
                );
              },
            ),
          );
        },
      ),
    );
  }
}
