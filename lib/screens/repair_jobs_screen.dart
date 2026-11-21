import 'package:flutter/material.dart';
import '../database/local_database.dart';
import '../utils/formatting.dart';

class RepairJobsScreen extends StatefulWidget {
  final int? editRepairJobId;

  const RepairJobsScreen({super.key, this.editRepairJobId});

  @override
  State<RepairJobsScreen> createState() => _RepairJobsScreenState();
}

class _RepairJobsScreenState extends State<RepairJobsScreen> {
  List<Map<String, dynamic>> _repairJobs = [];
  List<Map<String, dynamic>> _customers = [];
  bool _isLoading = true;
  bool _editOpened = false;

  @override
  void initState() {
    super.initState();
    _loadRepairJobs();
  }

  Future<void> _loadRepairJobs() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final jobs = await LocalDatabase.getRepairJobs();
      final customers = await LocalDatabase.getCustomers();

      if (!mounted) return;

      setState(() {
        _repairJobs = jobs;
        _customers = customers;
        _isLoading = false;
      });

      final editId = widget.editRepairJobId;
      if (editId != null && !_editOpened) {
        _editOpened = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final matches = _repairJobs
              .where((item) => item['id'] == editId)
              .toList();
          final job = matches.isEmpty ? null : matches.first;
          if (mounted && job != null) {
            _showAddRepairJobDialog(job: job);
          }
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load repair jobs: $e')));
    }
  }

  Widget _responsiveFieldRow(Widget first, Widget second) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return Column(children: [first, const SizedBox(height: 12), second]);
        }

        return Row(
          children: [
            Expanded(child: first),
            const SizedBox(width: 16),
            Expanded(child: second),
          ],
        );
      },
    );
  }

  Future<void> _showAddRepairJobDialog({Map<String, dynamic>? job}) async {
    final isEditing = job != null;
    int? selectedCustomerId = job?['customer_id'] as int?;
    bool createNewCustomer = !isEditing && _customers.isEmpty;
    final customerNameController = TextEditingController();
    final customerPhoneController = TextEditingController();
    final customerEmailController = TextEditingController();
    final customerAddressController = TextEditingController();
    final brandController = TextEditingController(
      text: job?['device_brand']?.toString() ?? '',
    );
    final modelController = TextEditingController(
      text: job?['device_model']?.toString() ?? '',
    );
    final imeiController = TextEditingController(
      text: job?['imei']?.toString() ?? '',
    );
    final problemController = TextEditingController(
      text: job?['problem_description']?.toString() ?? '',
    );
    final diagnosisController = TextEditingController(
      text: job?['diagnosis']?.toString() ?? '',
    );
    final technicianController = TextEditingController(
      text: job?['technician']?.toString() ?? '',
    );
    final expectedCompletionController = TextEditingController(
      text: job?['expected_completion']?.toString() ?? '',
    );
    final notesController = TextEditingController(
      text: job?['notes']?.toString() ?? '',
    );
    final estimatedCostController = TextEditingController(
      text: ((job?['estimated_cost'] as num?)?.toDouble() ?? 0).toStringAsFixed(
        2,
      ),
    );

    final formKey = GlobalKey<FormState>();
    String status = job?['status']?.toString() ?? 'Received';
    final screenSize = MediaQuery.sizeOf(context);
    final dialogWidth = (screenSize.width - 120).clamp(180.0, 680.0);
    final formHeight = (screenSize.height - 210).clamp(120.0, 640.0);

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Repair Job' : 'New Repair Job'),
              content: SizedBox(
                width: dialogWidth.toDouble(),
                height: formHeight.toDouble(),
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Form(
                    key: formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!isEditing) ...[
                          if (dialogWidth < 360)
                            DropdownButtonFormField<bool>(
                              initialValue: createNewCustomer,
                              decoration: const InputDecoration(
                                labelText: 'Customer Option',
                              ),
                              items: [
                                if (_customers.isNotEmpty)
                                  const DropdownMenuItem(
                                    value: false,
                                    child: Text('Select Existing Customer'),
                                  ),
                                const DropdownMenuItem(
                                  value: true,
                                  child: Text('Add New Customer'),
                                ),
                              ],
                              onChanged: (value) {
                                if (value != null) {
                                  setDialogState(() {
                                    createNewCustomer = value;
                                  });
                                }
                              },
                            )
                          else
                            SegmentedButton<bool>(
                              segments: [
                                if (_customers.isNotEmpty)
                                  const ButtonSegment(
                                    value: false,
                                    label: Text('Existing Customer'),
                                    icon: Icon(Icons.person_outline),
                                  ),
                                const ButtonSegment(
                                  value: true,
                                  label: Text('New Customer'),
                                  icon: Icon(Icons.person_add_outlined),
                                ),
                              ],
                              selected: {createNewCustomer},
                              onSelectionChanged: (selection) {
                                setDialogState(() {
                                  createNewCustomer = selection.first;
                                });
                              },
                            ),
                          const SizedBox(height: 16),
                        ],
                        if (isEditing || !createNewCustomer) ...[
                          DropdownButtonFormField<int>(
                            initialValue: selectedCustomerId,
                            hint: const Text('Select customer'),
                            decoration: const InputDecoration(
                              labelText: 'Select Customer *',
                            ),
                            items: _customers.map((customer) {
                              final id = customer['id'] as int;
                              final name =
                                  customer['name']?.toString() ?? 'Customer';
                              return DropdownMenuItem<int>(
                                value: id,
                                child: Text(name),
                              );
                            }).toList(),
                            validator: (value) {
                              if (value == null) return 'Select a customer';
                              return null;
                            },
                            onChanged: (value) {
                              setDialogState(() {
                                selectedCustomerId = value;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                        ] else ...[
                          _responsiveFieldRow(
                            TextFormField(
                              controller: customerNameController,
                              decoration: const InputDecoration(
                                labelText: 'Customer Name *',
                              ),
                              validator: (value) {
                                if (createNewCustomer &&
                                    (value == null || value.trim().isEmpty)) {
                                  return 'Customer name is required';
                                }
                                return null;
                              },
                            ),
                            TextFormField(
                              controller: customerPhoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone Number *',
                              ),
                              validator: (value) {
                                if (createNewCustomer &&
                                    (value == null || value.trim().isEmpty)) {
                                  return 'Phone number is required';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 12),
                          _responsiveFieldRow(
                            TextFormField(
                              controller: customerEmailController,
                              keyboardType: TextInputType.emailAddress,
                              decoration: const InputDecoration(
                                labelText: 'Email (optional)',
                              ),
                            ),
                            TextFormField(
                              controller: customerAddressController,
                              decoration: const InputDecoration(
                                labelText: 'Address (optional)',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                        _responsiveFieldRow(
                          TextFormField(
                            controller: brandController,
                            decoration: const InputDecoration(
                              labelText: 'Device Brand *',
                              hintText: 'Apple',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Device brand is required';
                              }
                              return null;
                            },
                          ),
                          TextFormField(
                            controller: modelController,
                            decoration: const InputDecoration(
                              labelText: 'Device Model *',
                              hintText: 'iPhone 11',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Device model is required';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: problemController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Problem Description *',
                            hintText: 'Broken display / battery issue',
                            alignLabelWithHint: true,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Problem description is required';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: diagnosisController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Diagnosis',
                            hintText: 'Initial diagnosis',
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _responsiveFieldRow(
                          TextFormField(
                            controller: imeiController,
                            decoration: const InputDecoration(
                              labelText: 'IMEI',
                              hintText: 'Optional',
                            ),
                          ),
                          TextFormField(
                            controller: estimatedCostController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Estimated Cost',
                              prefixText: '₱ ',
                            ),
                            validator: (value) {
                              final amount = double.tryParse(value ?? '');
                              if (amount == null || amount < 0) {
                                return 'Enter a valid amount';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: status,
                          decoration: const InputDecoration(
                            labelText: 'Status',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'Received',
                              child: Text('Received'),
                            ),
                            DropdownMenuItem(
                              value: 'Diagnosing',
                              child: Text('Diagnosing'),
                            ),
                            DropdownMenuItem(
                              value: 'Waiting for Approval',
                              child: Text('Waiting for Approval'),
                            ),
                            DropdownMenuItem(
                              value: 'Waiting for Parts',
                              child: Text('Waiting for Parts'),
                            ),
                            DropdownMenuItem(
                              value: 'Approved',
                              child: Text('Approved'),
                            ),
                            DropdownMenuItem(
                              value: 'In Repair',
                              child: Text('In Repair'),
                            ),
                            DropdownMenuItem(
                              value: 'Ready for Release',
                              child: Text('Ready for Release'),
                            ),
                            DropdownMenuItem(
                              value: 'Completed',
                              child: Text('Completed'),
                            ),
                            DropdownMenuItem(
                              value: 'Released',
                              child: Text('Released'),
                            ),
                            DropdownMenuItem(
                              value: 'Cancelled',
                              child: Text('Cancelled'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setDialogState(() => status = value);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _responsiveFieldRow(
                          TextFormField(
                            controller: technicianController,
                            decoration: const InputDecoration(
                              labelText: 'Technician',
                              hintText: 'Optional',
                            ),
                          ),
                          TextFormField(
                            controller: expectedCompletionController,
                            decoration: const InputDecoration(
                              labelText: 'Expected Completion',
                              hintText: 'YYYY-MM-DD',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Notes',
                            hintText: 'Customer notes / billing remarks',
                            alignLabelWithHint: true,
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
                    try {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      String? optional(String value) {
                        return value.trim().isEmpty ? null : value.trim();
                      }

                      if (isEditing) {
                        await LocalDatabase.updateRepairJob(
                          id: job['id'] as int,
                          customerId: selectedCustomerId,
                          deviceBrand: brandController.text.trim(),
                          deviceModel: modelController.text.trim(),
                          imei: optional(imeiController.text),
                          problemDescription: problemController.text.trim(),
                          diagnosis: optional(diagnosisController.text),
                          status: status,
                          estimatedCost: double.parse(
                            estimatedCostController.text,
                          ),
                          finalCost:
                              (job['final_cost'] as num?)?.toDouble() ?? 0,
                          laborCost:
                              (job['labor_cost'] as num?)?.toDouble() ?? 0,
                          quotationTotal:
                              (job['quotation_total'] as num?)?.toDouble() ?? 0,
                          paymentAmount:
                              (job['payment_amount'] as num?)?.toDouble() ?? 0,
                          outstandingBalance:
                              (job['outstanding_balance'] as num?)
                                  ?.toDouble() ??
                              0,
                          technician: optional(technicianController.text),
                          repairStartedAt: job['repair_started_at']?.toString(),
                          repairCompletedAt: job['repair_completed_at']
                              ?.toString(),
                          releasedAt: job['released_at']?.toString(),
                          expectedCompletion: optional(
                            expectedCompletionController.text,
                          ),
                          completedAt: job['completed_at']?.toString(),
                          notes: optional(notesController.text),
                        );
                      } else if (createNewCustomer) {
                        await LocalDatabase.addRepairJobWithNewCustomer(
                          customerName: customerNameController.text.trim(),
                          customerPhone: customerPhoneController.text.trim(),
                          customerEmail: optional(customerEmailController.text),
                          customerAddress: optional(
                            customerAddressController.text,
                          ),
                          deviceBrand: brandController.text.trim(),
                          deviceModel: modelController.text.trim(),
                          imei: optional(imeiController.text),
                          problemDescription: problemController.text.trim(),
                          diagnosis: optional(diagnosisController.text),
                          status: status,
                          estimatedCost: double.parse(
                            estimatedCostController.text,
                          ),
                          technician: optional(technicianController.text),
                          expectedCompletion: optional(
                            expectedCompletionController.text,
                          ),
                          notes: optional(notesController.text),
                        );
                      } else {
                        await LocalDatabase.addRepairJob(
                          customerId: selectedCustomerId!,
                          deviceBrand: brandController.text.trim(),
                          deviceModel: modelController.text.trim(),
                          imei: optional(imeiController.text),
                          problemDescription: problemController.text.trim(),
                          diagnosis: optional(diagnosisController.text),
                          status: status,
                          estimatedCost: double.parse(
                            estimatedCostController.text,
                          ),
                          technician: optional(technicianController.text),
                          expectedCompletion: optional(
                            expectedCompletionController.text,
                          ),
                          notes: optional(notesController.text),
                        );
                      }

                      if (!dialogContext.mounted) return;

                      Navigator.pop(dialogContext);
                      await _loadRepairJobs();

                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Repair job saved successfully.'),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Failed to save repair job: $e'),
                        ),
                      );
                    }
                  },
                  child: const Text('Save Repair Job'),
                ),
              ],
            );
          },
        );
      },
    );

    customerNameController.dispose();
    customerPhoneController.dispose();
    customerEmailController.dispose();
    customerAddressController.dispose();
    brandController.dispose();
    modelController.dispose();
    imeiController.dispose();
    problemController.dispose();
    diagnosisController.dispose();
    technicianController.dispose();
    expectedCompletionController.dispose();
    notesController.dispose();
    estimatedCostController.dispose();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Received':
        return const Color(0xFF2563EB);

      case 'Diagnosing':
        return const Color(0xFFEA580C);

      case 'Waiting for Approval':
        return const Color(0xFFD97706);

      case 'Waiting for Parts':
        return const Color(0xFF7C3AED);

      case 'Approved':
        return const Color(0xFF0891B2);

      case 'In Repair':
        return const Color(0xFF7C3AED);

      case 'Ready for Release':
        return const Color(0xFF16A34A);

      case 'Completed':
        return const Color(0xFF15803D);

      case 'Released':
        return const Color(0xFF0F766E);

      case 'Cancelled':
        return const Color(0xFFDC2626);

      default:
        return const Color(0xFF64748B);
    }
  }

  Future<void> _deleteRepairJob(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete repair job?'),
        content: const Text(
          'This repair and its linked payment records will be deleted.',
        ),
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
      await LocalDatabase.deleteRepairJob(id);
      if (mounted) await _loadRepairJobs();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete repair job: $e')),
      );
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
          'Repair Jobs',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadRepairJobs,
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 8),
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
                        'Repair Jobs',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Track and manage customer repair jobs.',
                        style: TextStyle(color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),

                FilledButton.icon(
                  onPressed: _showAddRepairJobDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('New Repair Job'),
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
                child: _buildRepairJobsContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRepairJobsContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_repairJobs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.phone_android_outlined,
                size: 36,
                color: Color(0xFF2563EB),
              ),
            ),

            const SizedBox(height: 18),

            const Text(
              'No repair jobs yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF0F172A),
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Create a repair job when a customer brings in a device.',
              style: TextStyle(color: Color(0xFF64748B)),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: _showAddRepairJobDialog,
              icon: const Icon(Icons.add),
              label: const Text('Create Repair Job'),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: _repairJobs.length,
      separatorBuilder: (_, __) {
        return const Divider(height: 1);
      },
      itemBuilder: (context, index) {
        final job = _repairJobs[index];

        final id = job['id'];
        final brand = job['device_brand'] ?? '';
        final model = job['device_model'] ?? '';
        final problem = job['problem_description'] ?? '';
        final status = job['status'] ?? 'UNKNOWN';

        final cost = job['estimated_cost'] ?? 0;

        final statusColor = _statusColor(status);

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),

          leading: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.phone_android_outlined,
              color: Color(0xFF2563EB),
            ),
          ),

          title: Text(
            'REP-${id.toString().padLeft(5, '0')}',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),

          subtitle: Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              '$brand $model • $problem',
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    formatCurrency((cost as num).toDouble()),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF475569),
                    ),
                  ),
                ],
              ),
              PopupMenuButton<String>(
                tooltip: 'Repair actions',
                onSelected: (value) {
                  if (value == 'edit') {
                    _showAddRepairJobDialog(job: job);
                  } else if (value == 'delete') {
                    _deleteRepairJob(id as int);
                  }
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
