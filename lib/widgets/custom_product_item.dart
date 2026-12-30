import 'package:Kenz/core/theme/glass_surface.dart';
import 'package:flutter/material.dart';

class CustomProductItem extends StatelessWidget {
  final String title;
  final String price;
  final String image;
  final bool isFavorite;
  final double? discountPercentage;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final VoidCallback? onAddToCart;

  const CustomProductItem({
    super.key,
    required this.title,
    required this.price,
    required this.image,
    this.isFavorite = false,
    this.discountPercentage,
    this.onTap,
    this.onFavoriteTap,
    this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: GlassSurface(
        borderRadius: BorderRadius.circular(16),
        blurIntensity: 12,
        opacity: isDark ? 0.56 : 0.72,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: Image.network(
                      image,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: isDark ? Colors.grey[800] : Colors.grey[200],
                        child: const Icon(
                          Icons.broken_image,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                  ),
                  if (discountPercentage != null && discountPercentage! >= 5)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: GlassSurface(
                        borderRadius: BorderRadius.circular(8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        blurIntensity: 10,
                        opacity: 0.78,
                        tintColor: const Color(0xff4E0189),
                        elevated: false,
                        child: Text(
                          '-${discountPercentage!.round()}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onFavoriteTap,
                      child: GlassSurface(
                        width: 28,
                        height: 28,
                        borderRadius: BorderRadius.circular(14),
                        blurIntensity: 10,
                        opacity: isDark ? 0.6 : 0.78,
                        alignment: Alignment.center,
                        elevated: false,
                        child: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: isFavorite
                              ? Colors.red
                              : (isDark ? Colors.white : Colors.black),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '\$$price',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? const Color(0xffC084FC)
                              : const Color(0xff4E0189),
                        ),
                      ),
                      GestureDetector(
                        onTap: onAddToCart,
                        child: GlassSurface(
                          borderRadius: BorderRadius.circular(14),
                          padding: const EdgeInsets.all(4),
                          blurIntensity: 10,
                          opacity: 0.85,
                          tintColor: const Color(0xff4E0189),
                          elevated: false,
                          child: const Icon(
                            Icons.add,
                            size: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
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
