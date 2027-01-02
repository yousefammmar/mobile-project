// Joanne (Task 2) | Screens 2, 4–6, 8–12, 14–18 | Widgets pp. 12–13, 15–17, 19–23, 25–29 (statuses p. 38) | Firebase p. 7 | New, assigned, in progress and completed states. | Shared with Member 3, Member 4

enum RequestStatus {
  newRequest('new'),
  assigned('assigned'),
  inProgress('in_progress'),
  completed('completed'),
  overdue('overdue');

  //the status value stored in the firebase
  final String value;

  const RequestStatus(this.value);

  //converts the string value to the corresponding enum value
  static RequestStatus getValue(String value) {
    return RequestStatus.values.firstWhere(
          (status) => status.value == value,
    );
  }
}

