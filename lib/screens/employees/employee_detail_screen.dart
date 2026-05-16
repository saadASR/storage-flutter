import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/employees_provider.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/error_widget.dart';

class EmployeeDetailScreen extends ConsumerWidget {
  final int employeeId;

  const EmployeeDetailScreen({super.key, required this.employeeId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final employeeAsync = ref.watch(employeeProvider(employeeId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/employees'),
        ),
      ),
      body: employeeAsync.when(
        loading: () => const LoadingWidget(),
        error: (error, _) => ErrorDisplayWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(employeeProvider(employeeId)),
        ),
        data: (employee) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        child: Text(
                          employee.firstName.isNotEmpty
                              ? employee.firstName[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        employee.fullName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Chip(
                        label: Text(employee.position),
                        backgroundColor:
                            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.2),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Informations',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const Divider(),
                      _infoRow(context, Icons.email, 'Email', employee.email),
                      if (employee.phoneNumber != null && employee.phoneNumber!.isNotEmpty)
                        _infoRow(
                            context, Icons.phone, 'Téléphone', employee.phoneNumber!),
                      _infoRow(context, Icons.work, 'Poste', employee.position),
                      _infoRow(context, Icons.attach_money, 'Salaire', employee.formattedSalary),
                      if (employee.hireDate != null)
                        _infoRow(
                          context,
                          Icons.calendar_today,
                          'Date d\'embauche',
                          DateFormat('dd/MM/yyyy').format(employee.hireDate!),
                        ),
                      _infoRow(
                        context,
                        Icons.access_time,
                        'Années de service',
                        '${employee.yearsOfService} an(s)',
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoRow(
      BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}