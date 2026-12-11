typedef ProductDimensions = ({double width, double height, double depth});

typedef ProductReview = ({
  int rating,
  String comment,
  String date,
  String reviewerName,
  String reviewerEmail,
});

typedef ProductMetadata = ({
  String createdAt,
  String updatedAt,
  String barcode,
  String qrCode,
});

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
    List<String> tags = const [],
    this.sku,
    this.weight,
    this.dimensions,
    this.warrantyInformation,
    this.shippingInformation,
    this.availabilityStatus,
    List<ProductReview> reviews = const [],
    this.returnPolicy,
    this.minimumOrderQuantity,
    this.meta,
  }) : images = List.unmodifiable(images),
       tags = List.unmodifiable(tags),
       reviews = List.unmodifiable(reviews);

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
  final List<String> tags;
  final String? sku;
  final double? weight;
  final ProductDimensions? dimensions;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? availabilityStatus;
  final List<ProductReview> reviews;
  final String? returnPolicy;
  final int? minimumOrderQuantity;
  final ProductMetadata? meta;
}
