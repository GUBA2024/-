import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/requests_provider.dart';
import '../../../core/theme/app_theme.dart';

class CreateRequestScreen extends ConsumerStatefulWidget {
  const CreateRequestScreen({super.key});

  @override
  ConsumerState<CreateRequestScreen> createState() =>
      _CreateRequestScreenState();
}

class _CreateRequestScreenState extends ConsumerState<CreateRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _feeCtrl = TextEditingController();
  String? _selectedCity;
  String? _selectedSpecialty;
  DateTime? _scheduledAt;
  bool _isLoading = false;

  final List<String> _cities = ['القاهرة', 'الجيزة', 'الإسكندرية', 'المنصورة', 'أسيوط', 'الأقصر', 'السويس'];
  final List<String> _specialties = ['تجاري', 'جنائي', 'مدني', 'إداري', 'عمالي', 'أسري', 'عقاري'];

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _feeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    final req = await ref.read(requestsProvider.notifier).createRequest(
          title: _titleCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          city: _selectedCity!,
          specialty: _selectedSpecialty!,
          scheduledAt: _scheduledAt,
          fee: _feeCtrl.text.isEmpty ? null : double.tryParse(_feeCtrl.text),
        );
    setState(() => _isLoading = false);
    if (req != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم إنشاء الطلب بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء إنشاء الطلب'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('طلب جديد'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'عنوان الطلب',
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'مطلوب';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descCtrl,
                        decoration: const InputDecoration(
                          labelText: 'وصف الطلب',
                          prefixIcon: Icon(Icons.description_outlined),
                          alignLabelWithHint: true,
                        ),
                        maxLines: 4,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'مطلوب';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedCity,
                        decoration: const InputDecoration(
                          labelText: 'المدينة',
                          prefixIcon: Icon(Icons.location_on_outlined),
                        ),
                        items: _cities
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedCity = v),
                        validator: (v) => v == null ? 'اختر المدينة' : null,
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedSpecialty,
                        decoration: const InputDecoration(
                          labelText: 'التخصص',
                          prefixIcon: Icon(Icons.gavel_outlined),
                        ),
                        items: _specialties
                            .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                            .toList(),
                        onChanged: (v) => setState(() => _selectedSpecialty = v),
                        validator: (v) => v == null ? 'اختر التخصص' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _feeCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'الأجر (اختياري)',
                          hintText: 'مثال: 500',
                          prefixIcon: Icon(Icons.attach_money),
                          suffixText: 'جنيه',
                        ),
                        validator: (v) {
                          if (v != null && v.isNotEmpty) {
                            if (double.tryParse(v) == null || double.parse(v) < 0) {
                              return 'أدخل مبلغًا صحيحًا';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_today_outlined,
                            color: AppColors.primary),
                        title: Text(
                          _scheduledAt != null
                              ? '${_scheduledAt!.day}/${_scheduledAt!.month}/${_scheduledAt!.year}'
                              : 'الموعد (اختياري)',
                        ),
                        trailing: _scheduledAt != null
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () =>
                                    setState(() => _scheduledAt = null),
                              )
                            : const Icon(Icons.arrow_drop_down),
                        onTap: () async {
                          final d = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().add(const Duration(days: 1)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (d != null) setState(() => _scheduledAt = d);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('نشر الطلب'),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
