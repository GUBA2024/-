import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/service_request_model.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/requests_provider.dart';
import '../../../core/theme/app_theme.dart';

class RequestDetailScreen extends ConsumerWidget {
  final int requestId;
  const RequestDetailScreen({super.key, required this.requestId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requestAsync = ref.watch(requestDetailProvider(requestId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('تفاصيل الطلب')),
      body: requestAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('تعذّر تحميل الطلب\n$e')),
        data: (request) => _RequestDetailBody(request: request),
      ),
    );
  }
}

class _RequestDetailBody extends ConsumerStatefulWidget {
  final ServiceRequestModel request;
  const _RequestDetailBody({required this.request});

  @override
  ConsumerState<_RequestDetailBody> createState() => _RequestDetailBodyState();
}

class _RequestDetailBodyState extends ConsumerState<_RequestDetailBody> {
  bool _isAccepting = false;

  Future<void> _accept() async {
    setState(() => _isAccepting = true);
    final success = await ref
        .read(requestsProvider.notifier)
        .acceptRequest(widget.request.id);
    setState(() => _isAccepting = false);
    if (!mounted) return;
    if (success) {
      ref.invalidate(requestDetailProvider(widget.request.id));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم قبول الطلب بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذّر قبول الطلب'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final user = ref.watch(authProvider).user;
    final isCreator = user?.id == request.createdBy;
    final isAcceptor = user?.id == request.acceptedBy;
    final canAccept = request.isOpen && !isCreator;
    final canComplete = request.isInProgress && (isCreator || isAcceptor);
    final canCancel = (request.isOpen || request.isInProgress) && isCreator;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusBadge(status: request.status, label: request.statusLabel),
          const SizedBox(height: 16),
          Text(request.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          Text(
            request.description,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: 20),
          _InfoSection(request: request),
          if (request.creator != null) ...[
            const SizedBox(height: 20),
            _UserSection(title: 'الناشر', user: request.creator!, showContact: !request.isOpen),
          ],
          if (request.acceptedByUser != null) ...[
            const SizedBox(height: 12),
            _UserSection(title: 'المنفّذ', user: request.acceptedByUser!, showContact: true),
          ],
          const SizedBox(height: 32),
          if (canAccept)
            ElevatedButton.icon(
              onPressed: _isAccepting ? null : _accept,
              icon: _isAccepting
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.check_circle_outline),
              label: const Text('قبول الطلب'),
            ),
          if (canComplete)
            ElevatedButton.icon(
              onPressed: () async {
                final ok = await ref
                    .read(requestsProvider.notifier)
                    .completeRequest(request.id);
                if (ok && mounted) {
                  ref.invalidate(requestDetailProvider(request.id));
                }
              },
              icon: const Icon(Icons.done_all),
              label: const Text('تمييز كمكتمل'),
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            ),
          if (canCancel) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final ok = await ref
                    .read(requestsProvider.notifier)
                    .cancelRequest(request.id);
                if (ok && mounted) {
                  ref.invalidate(requestDetailProvider(request.id));
                }
              },
              icon: const Icon(Icons.cancel_outlined),
              label: const Text('إلغاء الطلب'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.error,
                side: const BorderSide(color: AppColors.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  final String label;

  const _StatusBadge({required this.status, required this.label});

  Color get color {
    switch (status) {
      case 'open':
        return AppColors.success;
      case 'in_progress':
        return AppColors.accent;
      case 'completed':
        return AppColors.textSecondary;
      default:
        return AppColors.error;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13),
      ),
    );
  }
}

class _InfoSection extends StatelessWidget {
  final ServiceRequestModel request;
  const _InfoSection({required this.request});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            _InfoRow(icon: Icons.location_on_outlined, label: 'المدينة', value: request.city),
            _InfoRow(icon: Icons.gavel_outlined, label: 'التخصص', value: request.specialty),
            if (request.fee != null)
              _InfoRow(
                icon: Icons.attach_money,
                label: 'الأجر',
                value: '${request.fee!.toStringAsFixed(0)} جنيه',
              ),
            if (request.scheduledAt != null)
              _InfoRow(
                icon: Icons.calendar_today_outlined,
                label: 'الموعد',
                value:
                    '${request.scheduledAt!.day}/${request.scheduledAt!.month}/${request.scheduledAt!.year}',
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}

class _UserSection extends StatelessWidget {
  final String title;
  final dynamic user;
  final bool showContact;

  const _UserSection({
    required this.title,
    required this.user,
    required this.showContact,
  });

  @override
  Widget build(BuildContext context) {
    final profile = user.profile;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: AppColors.primary)),
            const SizedBox(height: 8),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  child: Text(
                    user.name.isNotEmpty ? user.name[0] : '؟',
                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user.name, style: Theme.of(context).textTheme.titleMedium),
                    if (profile?.city != null)
                      Text(profile.city, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ],
            ),
            if (showContact && profile != null) ...[
              const SizedBox(height: 10),
              const Divider(),
              const SizedBox(height: 6),
              if (profile.phone != null)
                _ContactRow(icon: Icons.phone_outlined, label: profile.phone!),
              if (profile.whatsapp != null)
                _ContactRow(icon: Icons.chat_outlined, label: profile.whatsapp!),
            ] else if (!showContact) ...[
              const SizedBox(height: 8),
              Text(
                'بيانات التواصل تظهر بعد قبول الطلب',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.accent),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ContactRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.accent),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
