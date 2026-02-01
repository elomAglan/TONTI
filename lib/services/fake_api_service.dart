import '../models/group.dart';
import '../models/member.dart';

class FakeApiService {
  static List<Group> getGroups() {
    return [
      Group(
        name: 'Tontine Alpha',
        totalAmount: 50000,
        members: [
          Member(name: 'Alice', hasPaid: true),
          Member(name: 'Bob', hasPaid: false),
          Member(name: 'Charlie', hasPaid: true),
        ],
      ),
      Group(
        name: 'Tontine Beta',
        totalAmount: 30000,
        members: [
          Member(name: 'David', hasPaid: true),
          Member(name: 'Eva', hasPaid: false),
        ],
      ),
    ];
  }
}
