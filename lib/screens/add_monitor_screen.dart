import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../providers/monitors_provider.dart';
import '../models/monitor.dart';

class AddMonitorScreen extends StatefulWidget {
  const AddMonitorScreen({super.key, this.editMonitor});

  final Monitor? editMonitor;

  @override
  State<AddMonitorScreen> createState() => _AddMonitorScreenState();
}

class _AddMonitorScreenState extends State<AddMonitorScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _urlController;
  late TextEditingController _intervalController;
  late TextEditingController _timeoutController;
  late TextEditingController _expectedCodesController;
  late TextEditingController _keywordsController;

  bool get isEditing => widget.editMonitor != null;

  @override
  void initState() {
    super.initState();
    final m = widget.editMonitor;
    _nameController = TextEditingController(text: m?.name ?? 'My Website');
    _urlController = TextEditingController(text: m?.url ?? 'https://example.com');
    _intervalController = TextEditingController(text: '${m?.intervalSeconds ?? 60}');
    _timeoutController = TextEditingController(text: '${m?.timeoutSeconds ?? 10}');
    _expectedCodesController = TextEditingController(text: m?.expectedStatusCodes ?? '200');
    _keywordsController = TextEditingController(text: m?.keywords ?? 'success,healthy');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    _intervalController.dispose();
    _timeoutController.dispose();
    _expectedCodesController.dispose();
    _keywordsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final interval = int.tryParse(_intervalController.text.trim()) ?? 60;
    final timeout = int.tryParse(_timeoutController.text.trim()) ?? 10;
    if (interval < 15) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Interval must be at least 15 seconds')),
      );
      return;
    }
    final provider = context.read<MonitorsProvider>();
    if (isEditing) {
      final m = widget.editMonitor!;
      final updated = m.copyWith(
        name: _nameController.text.trim(),
        url: _urlController.text.trim(),
        intervalSeconds: interval,
        timeoutSeconds: timeout,
        expectedStatusCodes: _expectedCodesController.text.trim(),
        keywords: _keywordsController.text.trim(),
      );
      await provider.updateMonitor(updated);
    } else {
      final monitor = Monitor(
        id: const Uuid().v4(),
        name: _nameController.text.trim(),
        url: _urlController.text.trim(),
        intervalSeconds: interval,
        timeoutSeconds: timeout,
        expectedStatusCodes: _expectedCodesController.text.trim(),
        keywords: _keywordsController.text.trim(),
      );
      await provider.addMonitor(monitor);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Monitor' : 'Add New Monitor'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'My Website',
                        helperText: 'Display name for this monitor',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _urlController,
                      decoration: const InputDecoration(
                        labelText: 'URL *',
                        hintText: 'https://example.com',
                        helperText: 'Full URL including https://',
                      ),
                      keyboardType: TextInputType.url,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Required';
                        final uri = Uri.tryParse(v.trim());
                        if (uri == null || !uri.isAbsolute) return 'Invalid URL';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _intervalController,
                      decoration: const InputDecoration(
                        labelText: 'Interval (seconds)',
                        hintText: '60',
                        helperText: 'How often to check',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 15) return 'Min 15';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _timeoutController,
                      decoration: const InputDecoration(
                        labelText: 'Timeout (seconds)',
                        hintText: '10',
                        helperText: 'Request timeout',
                      ),
                      keyboardType: TextInputType.number,
                      validator: (v) {
                        final n = int.tryParse(v ?? '');
                        if (n == null || n < 1) return 'Min 1';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expectedCodesController,
                      decoration: const InputDecoration(
                        labelText: 'Expected Status Codes',
                        hintText: '200',
                        helperText: 'Comma-separated HTTP status codes',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        for (final s in v.split(',')) {
                          final n = int.tryParse(s.trim());
                          if (n == null || n < 100 || n > 599) return 'Invalid code';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _keywordsController,
                      decoration: const InputDecoration(
                        labelText: 'Keywords',
                        hintText: 'success,healthy',
                        helperText: 'Keywords to find in response (optional)',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text(isEditing ? 'Save Monitor' : 'Add Monitor'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
