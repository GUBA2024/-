import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/api_client.dart';
import '../models/service_request_model.dart';

class RequestsState {
  final List<ServiceRequestModel> requests;
  final bool isLoading;
  final String? error;
  final bool hasMore;
  final int currentPage;

  const RequestsState({
    this.requests = const [],
    this.isLoading = false,
    this.error,
    this.hasMore = true,
    this.currentPage = 1,
  });

  RequestsState copyWith({
    List<ServiceRequestModel>? requests,
    bool? isLoading,
    String? error,
    bool? hasMore,
    int? currentPage,
  }) {
    return RequestsState(
      requests: requests ?? this.requests,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      hasMore: hasMore ?? this.hasMore,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

class RequestsNotifier extends StateNotifier<RequestsState> {
  final ApiClient _api;

  RequestsNotifier(this._api) : super(const RequestsState());

  Future<void> fetchRequests({
    String? city,
    String? specialty,
    String? status,
    String? q,
    bool refresh = false,
  }) async {
    if (state.isLoading) return;
    if (refresh) {
      state = const RequestsState();
    }
    if (!state.hasMore) return;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final params = <String, dynamic>{'page': state.currentPage};
      if (city != null) params['city'] = city;
      if (specialty != null) params['specialty'] = specialty;
      if (status != null) params['status'] = status;
      if (q != null && q.isNotEmpty) params['q'] = q;

      final response = await _api.get('/requests', queryParams: params);
      final data = response.data['data'];
      final items = (data['data'] as List)
          .map((e) => ServiceRequestModel.fromJson(e as Map<String, dynamic>))
          .toList();
      final lastPage = data['last_page'] as int;
      final current = data['current_page'] as int;

      state = state.copyWith(
        requests: refresh ? items : [...state.requests, ...items],
        isLoading: false,
        hasMore: current < lastPage,
        currentPage: current + 1,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: 'تعذّر تحميل الطلبات');
    }
  }

  Future<ServiceRequestModel?> createRequest({
    required String title,
    required String description,
    required String city,
    required String specialty,
    DateTime? scheduledAt,
    double? fee,
  }) async {
    try {
      final response = await _api.post('/requests', data: {
        'title': title,
        'description': description,
        'city': city,
        'specialty': specialty,
        if (scheduledAt != null) 'scheduled_at': scheduledAt.toIso8601String(),
        if (fee != null) 'fee': fee,
      });
      final req = ServiceRequestModel.fromJson(response.data['data']);
      state = state.copyWith(
        requests: [req, ...state.requests],
      );
      return req;
    } catch (_) {
      return null;
    }
  }

  Future<bool> acceptRequest(int id) async {
    try {
      await _api.post('/requests/$id/accept');
      await fetchRequests(refresh: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> completeRequest(int id) async {
    try {
      await _api.post('/requests/$id/complete');
      await fetchRequests(refresh: true);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cancelRequest(int id) async {
    try {
      await _api.post('/requests/$id/cancel');
      await fetchRequests(refresh: true);
      return true;
    } catch (_) {
      return false;
    }
  }
}

final requestsProvider = StateNotifierProvider<RequestsNotifier, RequestsState>((ref) {
  return RequestsNotifier(ref.watch(apiClientProvider));
});

final myRequestsProvider = FutureProvider<List<ServiceRequestModel>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get('/requests/my');
  return (response.data['data']['data'] as List)
      .map((e) => ServiceRequestModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

final myJobsProvider = FutureProvider<List<ServiceRequestModel>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get('/requests/jobs');
  return (response.data['data']['data'] as List)
      .map((e) => ServiceRequestModel.fromJson(e as Map<String, dynamic>))
      .toList();
});

final requestDetailProvider =
    FutureProvider.family<ServiceRequestModel, int>((ref, id) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get('/requests/$id');
  return ServiceRequestModel.fromJson(response.data['data'] as Map<String, dynamic>);
});
