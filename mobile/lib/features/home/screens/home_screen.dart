import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/requests_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../requests/widgets/request_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();
  String? _selectedCity;
  String? _selectedSpecialty;
  final ScrollController _scrollCtrl = ScrollController();

  final List<String> _cities = ['القاهرة', 'الجيزة', 'الإسكندرية', 'المنصورة', 'أسيوط', 'الأقصر', 'السويس'];
  final List<String> _specialties = ['تجاري', 'جنائي', 'مدني', 'إداري', 'عمالي', 'أسري', 'عقاري'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(requestsProvider.notifier).fetchRequests(status: 'open', refresh: true);
    });
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 200) {
      _loadMore();
    }
  }

  void _loadMore() {
    ref.read(requestsProvider.notifier).fetchRequests(
          city: _selectedCity,
          specialty: _selectedSpecialty,
          status: 'open',
          q: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
        );
  }

  void _applyFilters() {
    ref.read(requestsProvider.notifier).fetchRequests(
          city: _selectedCity,
          specialty: _selectedSpecialty,
          status: 'open',
          q: _searchCtrl.text.trim().isEmpty ? null : _searchCtrl.text.trim(),
          refresh: true,
        );
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(requestsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('دليل المحامين'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => context.push('/create-request'),
            tooltip: 'طلب جديد',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref
            .read(requestsProvider.notifier)
            .fetchRequests(status: 'open', refresh: true),
        child: CustomScrollView(
          controller: _scrollCtrl,
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  children: [
                    // Search field
                    TextField(
                      controller: _searchCtrl,
                      decoration: InputDecoration(
                        hintText: 'ابحث عن طلب...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _applyFilters();
                                },
                              )
                            : null,
                      ),
                      onSubmitted: (_) => _applyFilters(),
                      onChanged: (v) {
                        if (v.isEmpty) _applyFilters();
                      },
                    ),
                    const SizedBox(height: 12),
                    // Filters row
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _FilterChip(
                            label: _selectedCity ?? 'المدينة',
                            selected: _selectedCity != null,
                            onTap: () => _showPicker(context, _cities, (v) {
                              setState(() => _selectedCity = v);
                              _applyFilters();
                            }),
                          ),
                          const SizedBox(width: 8),
                          _FilterChip(
                            label: _selectedSpecialty ?? 'التخصص',
                            selected: _selectedSpecialty != null,
                            onTap: () =>
                                _showPicker(context, _specialties, (v) {
                              setState(() => _selectedSpecialty = v);
                              _applyFilters();
                            }),
                          ),
                          if (_selectedCity != null || _selectedSpecialty != null) ...[
                            const SizedBox(width: 8),
                            ActionChip(
                              label: const Text('مسح الفلاتر'),
                              onPressed: () {
                                setState(() {
                                  _selectedCity = null;
                                  _selectedSpecialty = null;
                                });
                                _applyFilters();
                              },
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (state.error != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(state.error!, style: const TextStyle(color: AppColors.error)),
                ),
              ),
            if (state.requests.isEmpty && !state.isLoading)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox_outlined, size: 64, color: AppColors.textSecondary),
                      const SizedBox(height: 12),
                      Text('لا توجد طلبات متاحة',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == state.requests.length) {
                        return state.isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(16),
                                child: Center(child: CircularProgressIndicator()),
                              )
                            : const SizedBox.shrink();
                      }
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: RequestCard(request: state.requests[index]),
                      );
                    },
                    childCount: state.requests.length + 1,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context, List<String> items, Function(String) onSelect) {
    showModalBottomSheet(
      context: context,
      builder: (_) => ListView(
        shrinkWrap: true,
        children: items
            .map((item) => ListTile(
                  title: Text(item),
                  onTap: () {
                    onSelect(item);
                    Navigator.pop(context);
                  },
                ))
            .toList(),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.primary.withOpacity(0.1),
      checkmarkColor: AppColors.primary,
    );
  }
}
