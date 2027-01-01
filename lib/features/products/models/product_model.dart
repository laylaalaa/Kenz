class ProductModel {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final int stock;
  final double discountPercentage;
  final double rating;

  ProductModel({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.stock,
    this.discountPercentage = 0.0,
    this.rating = 4.0,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      title: json['title'],
      price: (json['price'] as num).toDouble(),
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      image: json['thumbnail'] ?? json['image'] ?? '',
      stock: json['stock'] ?? 0,
      discountPercentage:
          (json['discountPercentage'] as num?)?.toDouble() ?? 0.0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
      'stock': stock,
      'discountPercentage': discountPercentage,
      'rating': rating,
    };
  }
}

extension ProductLocalization on ProductModel {
  String getLocalizedDescription(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    if (!isArabic) {
      return description.isNotEmpty
          ? description
          : 'High quality product crafted for everyday use.';
    }

    switch (id) {
      case 101:
        return 'ساعة يد كوارتز فاخرة مع حزام من الستانلس ستيل.';
      case 102:
        return 'حذاء رياضي فاخر للجري عالي الأداء.';
      case 103:
        return 'سماعات أذن لاسلكية بتقنية إلغاء الضوضاء.';
      case 104:
        return 'تلفزيون ذكي شاشة OLED فائقة الدقة 4K Ultra HD.';
      case 105:
        return 'هودي أنيق ودافئ للجنسين بطانة صوفية.';
      case 106:
        return 'جاكيت شتوي عصري معزول للاستخدام الخارجي.';
      default:
        if (category.contains('watch')) {
          return 'ساعة أنيقة وعالية الجودة مصممة لتناسب إطلالتك اليومية.';
        } else if (category.contains('shoe')) {
          return 'حذاء مريح وأنيق مصمم خصيصاً لراحة قدميك طوال اليوم.';
        } else if (category.contains('electronic') || category.contains('mobile')) {
          return 'جهاز إلكتروني ذكي بتقنيات حديثة وعالية الأداء.';
        } else if (category.contains('shirt') || category.contains('men')) {
          return 'ملابس عصرية مصنوعة من أجود الخامات لضمان الراحة والأناقة.';
        }
        return description.isNotEmpty
            ? description
            : 'منتج عالي الجودة مصمم بعناية للاستخدام اليومي.';
    }
  }
}

