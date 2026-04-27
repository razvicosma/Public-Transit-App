class Subscription {
  final String id;
  final String name;
  final double price;
  final String duration;
  final bool isStudentEligible;

  const Subscription({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
    required this.isStudentEligible,
  });

  static List<Subscription> get availableOptions => [
    const Subscription(
      id: 'monthly_pass',
      name: 'Monthly Pass',
      price: 70.0,
      duration: '30 Days',
      isStudentEligible: true,
    ),
    const Subscription(
      id: 'weekly_pass',
      name: 'Weekly Pass',
      price: 25.0,
      duration: '7 Days',
      isStudentEligible: false,
    ),
    const Subscription(
      id: 'daily_pass',
      name: 'Day Pass',
      price: 6.0,
      duration: '24 Hours',
      isStudentEligible: false,
    ),
  ];
}
