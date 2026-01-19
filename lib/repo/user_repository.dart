import '../models/user.dart';

class UserRepository {
  static List<User> getUsers() {
    return [
      User(
        id: '1',
        name: 'John Doe',
        email: 'john@example.com',
        role: 'Admin',
        status: 'Active',
        joinDate: DateTime(2023, 1, 15),
      ),
      User(
        id: '2',
        name: 'Jane Smith',
        email: 'jane@example.com',
        role: 'Manager',
        status: 'Active',
        joinDate: DateTime(2023, 2, 20),
      ),
      User(
        id: '3',
        name: 'Mike Johnson',
        email: 'mike@example.com',
        role: 'User',
        status: 'Inactive',
        joinDate: DateTime(2023, 3, 10),
      ),
      User(
        id: '4',
        name: 'Sarah Wilson',
        email: 'sarah@example.com',
        role: 'User',
        status: 'Active',
        joinDate: DateTime(2023, 4, 5),
      ),
    ];
  }
}