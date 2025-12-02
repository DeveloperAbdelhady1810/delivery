class AuthUser {
  final String id;
  final String name;
  final String email;
  final String national_id;
  final String imageUrl;
  final String phone;
  final String car_type;
  final String rating;
  final String reviewCount;
  final String withLoading;
  final String password;
  final String car_letters;
  final String car_numbers;
  final String total_orders;
  final String cancel_rate;
  AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.national_id,
    required this.imageUrl,
    required this.phone,
    required this.car_type,
    required this.rating,
    required this.reviewCount,
    required this.withLoading,
    required this.password,
    required this.car_letters,
    required this.car_numbers,
    required this.total_orders,
    required this.cancel_rate,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      // id: json['id']?.toString() ?? '',
      // name: json['name'] ?? '',
      // phone: json['phone'] ?? '',
      // token: json['token'] ?? '',
      id:json['id'].toString(),
      name:json['name']??'',
      email:json['email']??'',
      national_id:json['national_id']??'',
      imageUrl:json['imageUrl']??'',
      phone:json['phone']??'',
      car_type:json['car_type']??'',
      rating:json['rating']??'',
      reviewCount:json['reviewCount']??'',
      withLoading:json['withLoading']??'',
      password:json['password']??'',
      car_letters:json['car_letters']??'غير محدد',
      car_numbers:json['car_numbers']??'غير محدد',
      total_orders:json['total_orders']??"0",
      cancel_rate:json['cancel_rate']??"0",
    );
  }

  Map<String, dynamic> toJson() => {
    'id':id,
    'name':name,
    'email':email,
    'national_id':national_id,
    'imageUrl':imageUrl,
    'phone':phone,
    'car_type':car_type,
    'rating':rating,
    'reviewCount':reviewCount,
    'withLoading':withLoading,
    'password':password,
    'car_letters':car_letters,
    'car_numbers':car_numbers,
    'total_orders':total_orders,
    'cancel_rate':cancel_rate,
  };
}

