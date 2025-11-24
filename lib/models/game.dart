class Game {
  final String name;
  final int price;
  final int discount;
  final String image;

  Game({
    required this.name,
    required this.price,
    required this.discount,
    required this.image,
  });

  factory Game.fromJson(Map<String, dynamic> json) => Game(
    name: json['name'] as String,
    price: (json['price'] as num).toInt(),
    discount: (json['discount'] as num).toInt(),
    image: json['image'] as String,
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'price': price,
    'discount': discount,
    'image': image,
  };

  double get priceAfterDiscount => price * (1 - discount / 100);
}
