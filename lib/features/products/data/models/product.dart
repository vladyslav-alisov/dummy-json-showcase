class Product {
  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    this.brand,
    required this.thumbnail,
    required List<String> images,
  }) : images = List.unmodifiable(images);

  factory Product.fromJson(Object? json) {
    if (json
        case final Map<String, Object?> fields &&
            {
              'id': final int id,
              'title': final String title,
              'description': final String description,
              'category': final String category,
              'price': final num price,
              'discountPercentage': final num discountPercentage,
              'rating': final num rating,
              'stock': final int stock,
              'thumbnail': final String thumbnail,
              'images': final List<Object?> images,
            }
        when images.every((image) => image is String)) {
      final brand = switch (fields['brand']) {
        final String? value => value,
        _ => throw const FormatException('Invalid product brand.'),
      };
      return Product(
        id: id,
        title: title,
        description: description,
        category: category,
        price: price.toDouble(),
        discountPercentage: discountPercentage.toDouble(),
        rating: rating.toDouble(),
        stock: stock,
        brand: brand,
        thumbnail: thumbnail,
        images: images.cast<String>(),
      );
    }
    throw const FormatException('Invalid product response.');
  }

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String? brand;
  final String thumbnail;
  final List<String> images;

  Map<String, Object> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'price': price,
      'discountPercentage': discountPercentage,
      'rating': rating,
      'stock': stock,
      'brand': ?brand,
      'thumbnail': thumbnail,
      'images': images,
    };
  }
}
