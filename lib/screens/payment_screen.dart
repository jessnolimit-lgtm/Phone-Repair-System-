import 'package:flutter/material.dart';

import '../database/local_database.dart';
import '../utils/formatting.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  List<Map<String, dynamic>> _payments = [];
  List<Map<String, dynamic>> _repairJobs = [];
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    if (mounted) setState(() => _isLoading = true);

    try {
      final results = await Future.wait([
        LocalDatabase.getPayments(),
        LocalDatabase.getRepairJobs(),
        LocalDatabase.getCustomers(),
      ]);
      if (!mounted) return;
      setState(() {
        _payments = results[0];
        _repairJobs = results[1];
        _customers = results[2];
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load payments: $e')));
    }
  }

  double _repairTotal(Map<String, dynamic> repair) {
    final finalCost = (repair['final_cost'] as num?)?.toDouble() ?? 0;
    if (finalCost > 0) return finalCost;
    final estimatedCost = (repair['estimated_cost'] as num?)?.toDouble() ?? 0;
    if (estimatedCost > 0) return estimatedCost;
    return (repair['quotation_total'] as num?)?.toDouble() ?? 0;
  }

  String _customerForRepair(int customerId) {
    for (final customer in _customers) {
      if (customer['id'] == customerId) {
        return customer['name']?.toString() ?? 'Customer';
      }
    }
    return 'Customer';
  }

  Future<void> _showPaymentDialog({Map<String, dynamic>? payment}) async {
    if (_repairJobs.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Create a repair job before recording a payment.'),
        ),
      );
      return;
    }

    final editing = payment != null;
    int? repairId = payment?['repair_id'] as int?;
    if (repairId == null ||
        !_repairJobs.any((repair) => repair['id'] == repairId)) {
      repairId = _repairJobs.first['id'] as int;
    }
    final amountController = TextEditingController(
      text: payment?['amount']?.toString() ?? '',
    );
    final referenceController = TextEditingController(
      text: payment?['reference_number']?.toString() ?? '',
    );
    var method = payment?['payment_method']?.toString() ?? 'Cash';
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) {
          final selectedRepair = _repairJobs.firstWhere(
            (repair) => repair['id'] == repairId,
          );
          final total = _repairTotal(selectedRepair);
          final paid =
              (selectedRepair['payment_amount'] as num?)?.toDouble() ?? 0;
          final balance = (total - paid).clamp(0, double.infinity).toDouble();

          return AlertDialog(
            title: Text(editing ? 'Edit Payment' : 'Record Payment'),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<int>(
                        initialValue: repairId,
                        decoration: const InputDecoration(
                          labelText: 'Repair Job *',
                        ),
                        items: _repairJobs.map((repair) {
                          final id = repair['id'] as int;
                          final customerId = repair['customer_id'] as int;
                          final device =
                              '${repair['device_brand'] ?? ''} ${repair['device_model'] ?? ''}'
                                  .trim();
                          return DropdownMenuItem(
                            value: id,
                            child: Text(
                              'REP-${id.toString().padLeft(5, '0')} • '
                              '${_customerForRepair(customerId)} • $device',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => repairId = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      _BalanceSummary(
                        total: total,
                        paid: paid,
                        balance: balance,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: amountController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Payment Amount *',
                          prefixText: '₱ ',
                        ),
                        validator: (value) {
                          final amount = double.tryParse(value ?? '');
                          if (amount == null || amount <= 0) {
                            return 'Enter a valid payment amount';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: method,
                        decoration: const InputDecoration(
                          labelText: 'Payment Method',
                        ),
                        items: const [
                          DropdownMenuItem(value: 'Cash', child: Text('Cash')),
                          DropdownMenuItem(
                            value: 'GCash',
                            child: Text('GCash'),
                          ),
                          DropdownMenuItem(
                            value: 'Bank Transfer',
                            child: Text('Bank Transfer'),
                          ),
                          DropdownMenuItem(value: 'Card', child: Text('Card')),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() => method = value);
                          }
                        },
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: referenceController,
                        decoration: const InputDecoration(
                          labelText: 'Reference Number (optional)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final repair = selectedRepair;
                  final customerId = repair['customer_id'] as int;
                  final customerName = _customerForRepair(customerId);
                  final amount = double.parse(amountController.text);
                  final reference = referenceController.text.trim().isEmpty
                      ? null
                      : referenceController.text.trim();
                  try {
                    if (editing) {
                      await LocalDatabase.updatePayment(
                        id: payment['id'] as int,
                        amount: amount,
                        paymentMethod: method,
                        status:
                            payment['status']?.toString() ?? 'Partially Paid',
                        referenceNumber: reference,
                        repairId: repairId,
                        customerName: customerName,
                      );
                    } else {
                      await LocalDatabase.addPayment(
                        repairId: repairId,
                        customerName: customerName,
                        amount: amount,
                        paymentMethod: method,
                        referenceNumber: reference,
                      );
                    }
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext);
                    await _loadPayments();
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          editing
                              ? 'Payment updated successfully.'
                              : 'Payment recorded successfully.',
                        ),
                      ),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Failed to save payment: $e')),
                    );
                  }
                },
                child: Text(editing ? 'Save Changes' : 'Save Payment'),
              ),
            ],
          );
        },
      ),
    );

    amountController.dispose();
    referenceController.dispose();
  }

  Future<void> _deletePayment(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Payment?'),
        content: const Text('This payment record will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await LocalDatabase.deletePayment(id);
      if (mounted) await _loadPayments();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to delete payment: $e')));
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Paid':
        return Colors.green;
      case 'Partially Paid':
        return Colors.orange;
      case 'Not Paid':
      case 'Unpaid':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Payments',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadPayments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Payments',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Record and manage repair payments and balances.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: _showPaymentDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Record Payment'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                child: _buildPaymentList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.payments_outlined,
              size: 60,
              color: Color(0xFF64748B),
            ),
            const SizedBox(height: 16),
            const Text(
              'No payments yet',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Record the first payment against a repair job.',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _showPaymentDialog,
              icon: const Icon(Icons.add),
              label: const Text('Record Payment'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _payments.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final payment = _payments[index];
        final id = payment['id'] as int;
        final amount = (payment['amount'] as num?)?.toDouble() ?? 0;
        final repairId = payment['repair_id'] as int?;
        final total = _repairTotal(payment);
        final paid = (payment['payment_amount'] as num?)?.toDouble() ?? amount;
        final balance =
            (payment['outstanding_balance'] as num?)?.toDouble() ?? 0;
        final status = payment['status']?.toString() ?? 'Not Paid';
        final customer =
            payment['linked_customer_name']?.toString() ??
            payment['customer_name']?.toString() ??
            'Customer';
        final device = [
          payment['device_brand']?.toString(),
          payment['device_model']?.toString(),
        ].whereType<String>().where((part) => part.isNotEmpty).join(' ');
        final method = payment['payment_method']?.toString() ?? '';
        final reference = payment['reference_number']?.toString() ?? '';

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.payments_outlined,
              color: Color(0xFF2563EB),
            ),
          ),
          title: Text(
            repairId == null
                ? customer
                : 'REP-${repairId.toString().padLeft(5, '0')} • $customer',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              [
                if (device.isNotEmpty) device,
                if (method.isNotEmpty) method,
                if (reference.isNotEmpty) 'Ref: $reference',
                if (repairId != null)
                  'Total ${formatCurrency(total)} · Paid ${formatCurrency(paid)} · Balance ${formatCurrency(balance)}',
              ].join(' • '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatCurrency(amount),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(status).withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: _statusColor(status),
                      ),
                    ),
                  ),
                ],
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') _showPaymentDialog(payment: payment);
                  if (value == 'delete') _deletePayment(id);
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline),
                        SizedBox(width: 8),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BalanceSummary extends StatelessWidget {
  final double total;
  final double paid;
  final double balance;

  const _BalanceSummary({
    required this.total,
    required this.paid,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _AmountRow(label: 'Total amount', value: total),
          const SizedBox(height: 8),
          _AmountRow(label: 'Amount paid', value: paid),
          const Divider(height: 18),
          _AmountRow(label: 'Remaining balance', value: balance, bold: true),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Payment status',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                paid <= 0
                    ? 'Not Paid'
                    : paid < total
                    ? 'Partially Paid'
                    : 'Paid',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: paid <= 0
                      ? Colors.red
                      : paid < total
                      ? Colors.orange
                      : Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final double value;
  final bool bold;

  const _AmountRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: const Color(0xFF0F172A),
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(formatCurrency(value), style: style),
      ],
    );
  }
}
