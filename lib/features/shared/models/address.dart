class Address {
  const Address({
    required this.id,
    required this.label,
    required this.fullName,
    required this.phone,
    required this.city,
    required this.street,
    required this.building,
    this.isDefault = false,
  });

  final String id;
  final String label;
  final String fullName;
  final String phone;
  final String city;
  final String street;
  final String building;
  final bool isDefault;

  String get summary => '$street, $building, $city';
}
