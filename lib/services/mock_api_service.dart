class UserProfile {
  final String id;
  final String name;
  final String role;
  final String expiryDate;
  final List<LoadingHistoryItem> loadingHistory;

  UserProfile({
    required this.id,
    required this.name,
    required this.role,
    required this.expiryDate,
    this.loadingHistory = const <LoadingHistoryItem>[],
  });
}

class LoadingHistoryItem {
  final String subscriptionName;
  final String date;
  final String price;

  LoadingHistoryItem({
    required this.subscriptionName,
    required this.date,
    required this.price,
  });
}

class MockApiService {
  static final Map<String, UserProfile> _mockDb = {
    'f2523565': UserProfile(
      id: 'F2523565',
      name: 'COSMA VLAD',
      role: 'STUDENT',
      expiryDate: '05/26',
      loadingHistory: [
        LoadingHistoryItem(
          subscriptionName: "Monthly Pass",
          date: "2024-11-20",
          price: "0.00 RON",
        ),
      ],
    ),
    '8cc68acf': UserProfile(
      id: '8CC68ACF',
      name: 'COSMA RAZVAN',
      role: 'ACTIVE',
      expiryDate: '12/25',
      loadingHistory: [
        LoadingHistoryItem(
          subscriptionName: "Weekly Pass",
          date: "2024-12-10",
          price: "25.00 RON",
        ),
      ],
    ),
  };

  static Future<UserProfile?> fetchUser(String cardId) async {
    await Future.delayed(const Duration(seconds: 1));

    final id = cardId.toLowerCase().trim();

    for (var key in _mockDb.keys) {
      if (id.contains(key)) {
        return _mockDb[key];
      }
    }

    final newUser = UserProfile(
      id: cardId.toUpperCase(),
      name: 'UNKNOWN CARD',
      role: 'GUEST',
      expiryDate: 'N/A',
      loadingHistory: [],
    );

    _mockDb[id] = newUser;
    return newUser;
  }

  static Future<void> addTransaction(
    String cardId,
    String subName,
    double price,
  ) async {
    final id = cardId.toLowerCase().trim();
    for (var key in _mockDb.keys) {
      if (id.contains(key)) {
        final newItem = LoadingHistoryItem(
          subscriptionName: subName,
          date: DateTime.now().toString().split(' ')[0],
          price: "${price.toStringAsFixed(2)} RON",
        );

        _mockDb[key]!.loadingHistory.insert(0, newItem);
        return;
      }
    }
  }
}
