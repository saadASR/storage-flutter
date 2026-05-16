class Employee {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String position;
  final double salary;
  final DateTime? hireDate;
  final int yearsOfService;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Employee({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.phoneNumber,
    required this.position,
    required this.salary,
    this.hireDate,
    required this.yearsOfService,
    this.createdAt,
    this.updatedAt,
  });

  String get fullName => '$firstName $lastName'.trim();

  String get formattedSalary => '${salary.toStringAsFixed(2)} DH';

  factory Employee.fromJson(dynamic json) {
    if (json is! Map) {
      return Employee(
        id: 0,
        firstName: '',
        lastName: '',
        email: '',
        position: '',
        salary: 0,
        yearsOfService: 0,
      );
    }
    
    // Handle salary - might be int, double, or string
    double salaryValue = 0;
    var salaryField = json['salary'];
    if (salaryField is double) {
      salaryValue = salaryField;
    } else if (salaryField is int) {
      salaryValue = salaryField.toDouble();
    } else if (salaryField is String) {
      salaryValue = double.tryParse(salaryField) ?? 0;
    }
    
    return Employee(
      id: json['id'] ?? 0,
      firstName: json['first_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString(),
      position: json['position']?.toString() ?? '',
      salary: salaryValue,
      hireDate: json['hire_date'] != null ? DateTime.tryParse(json['hire_date'].toString()) : null,
      yearsOfService: json['years_of_service'] ?? 0,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone_number': phoneNumber,
      'position': position,
      'salary': salary,
      'hire_date': hireDate?.toIso8601String().split('T')[0],
    };
  }
}