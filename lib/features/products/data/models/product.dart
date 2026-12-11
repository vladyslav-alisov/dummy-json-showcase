import '../../domain/product.dart'
    show ProductDimensions, ProductMetadata, ProductReview;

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
    List<String>? tags,
    this.sku,
    this.weight,
    this.dimensions,
    this.warrantyInformation,
    this.shippingInformation,
    this.availabilityStatus,
    List<ProductReview>? reviews,
    this.returnPolicy,
    this.minimumOrderQuantity,
    this.meta,
  }) : images = List.unmodifiable(images),
       tags = tags == null ? null : List.unmodifiable(tags),
       reviews = reviews == null ? null : List.unmodifiable(reviews);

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
      return Product(
        id: id,
        title: title,
        description: description,
        category: category,
        price: price.toDouble(),
        discountPercentage: discountPercentage.toDouble(),
        rating: rating.toDouble(),
        stock: stock,
        brand: _optional<String>(fields, 'brand'),
        thumbnail: thumbnail,
        images: images.cast<String>(),
        tags: _parseTags(fields['tags']),
        sku: _optional<String>(fields, 'sku'),
        weight: _optional<num>(fields, 'weight')?.toDouble(),
        dimensions: _parseDimensions(fields['dimensions']),
        warrantyInformation: _optional<String>(fields, 'warrantyInformation'),
        shippingInformation: _optional<String>(fields, 'shippingInformation'),
        availabilityStatus: _optional<String>(fields, 'availabilityStatus'),
        reviews: _optional<List<Object?>>(
          fields,
          'reviews',
        )?.map(_parseReview).toList(),
        returnPolicy: _optional<String>(fields, 'returnPolicy'),
        minimumOrderQuantity: _optional<int>(fields, 'minimumOrderQuantity'),
        meta: _parseMetadata(fields['meta']),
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
  final List<String>? tags;
  final String? sku;
  final double? weight;
  final ProductDimensions? dimensions;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? availabilityStatus;
  final List<ProductReview>? reviews;
  final String? returnPolicy;
  final int? minimumOrderQuantity;
  final ProductMetadata? meta;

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
      'tags': ?tags,
      'sku': ?sku,
      'weight': ?weight,
      if (dimensions case final value?)
        'dimensions': {
          'width': value.width,
          'height': value.height,
          'depth': value.depth,
        },
      'warrantyInformation': ?warrantyInformation,
      'shippingInformation': ?shippingInformation,
      'availabilityStatus': ?availabilityStatus,
      if (reviews case final values?)
        'reviews': [
          for (final review in values)
            {
              'rating': review.rating,
              'comment': review.comment,
              'date': review.date,
              'reviewerName': review.reviewerName,
              'reviewerEmail': review.reviewerEmail,
            },
        ],
      'returnPolicy': ?returnPolicy,
      'minimumOrderQuantity': ?minimumOrderQuantity,
      if (meta case final value?)
        'meta': {
          'createdAt': value.createdAt,
          'updatedAt': value.updatedAt,
          'barcode': value.barcode,
          'qrCode': value.qrCode,
        },
    };
  }

  static T? _optional<T extends Object>(
    Map<String, Object?> fields,
    String key,
  ) {
    return switch (fields[key]) {
      final T? value => value,
      _ => throw FormatException('Invalid product $key.'),
    };
  }

  static List<String>? _parseTags(Object? json) {
    return switch (json) {
      null => null,
      final List<Object?> tags when tags.every((tag) => tag is String) =>
        tags.cast<String>(),
      _ => throw const FormatException('Invalid product tags.'),
    };
  }

  static ProductDimensions? _parseDimensions(Object? json) {
    return switch (json) {
      null => null,
      {
        'width': final num width,
        'height': final num height,
        'depth': final num depth,
      } =>
        (
          width: width.toDouble(),
          height: height.toDouble(),
          depth: depth.toDouble(),
        ),
      _ => throw const FormatException('Invalid product dimensions.'),
    };
  }

  static ProductReview _parseReview(Object? json) {
    return switch (json) {
      {
        'rating': final int rating,
        'comment': final String comment,
        'date': final String date,
        'reviewerName': final String reviewerName,
        'reviewerEmail': final String reviewerEmail,
      } =>
        (
          rating: rating,
          comment: comment,
          date: date,
          reviewerName: reviewerName,
          reviewerEmail: reviewerEmail,
        ),
      _ => throw const FormatException('Invalid product review.'),
    };
  }

  static ProductMetadata? _parseMetadata(Object? json) {
    return switch (json) {
      null => null,
      {
        'createdAt': final String createdAt,
        'updatedAt': final String updatedAt,
        'barcode': final String barcode,
        'qrCode': final String qrCode,
      } =>
        (
          createdAt: createdAt,
          updatedAt: updatedAt,
          barcode: barcode,
          qrCode: qrCode,
        ),
      _ => throw const FormatException('Invalid product metadata.'),
    };
  }
}
