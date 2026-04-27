<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\ServiceRequest;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ServiceRequestController extends Controller
{
    public function index(Request $request)
    {
        $query = ServiceRequest::with(['creator.profile', 'acceptedBy.profile'])
            ->orderBy('created_at', 'desc');

        if ($request->filled('city')) {
            $query->where('city', $request->city);
        }
        if ($request->filled('specialty')) {
            $query->where('specialty', $request->specialty);
        }
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }
        if ($request->filled('q')) {
            $search = $request->q;
            $query->where(function ($q) use ($search) {
                $q->where('title', 'like', "%{$search}%")
                  ->orWhere('description', 'like', "%{$search}%");
            });
        }

        $requests = $query->paginate(15);

        return response()->json([
            'success' => true,
            'data' => $requests,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'required|string',
            'city' => 'required|string|max:255',
            'specialty' => 'required|string|max:255',
            'scheduled_at' => 'nullable|date',
            'fee' => 'nullable|numeric|min:0',
        ]);

        $serviceRequest = ServiceRequest::create([
            ...$validated,
            'created_by' => $request->user()->id,
            'status' => 'open',
        ]);

        $serviceRequest->load(['creator.profile', 'acceptedBy.profile']);

        return response()->json([
            'success' => true,
            'data' => $serviceRequest,
            'message' => 'تم إنشاء الطلب بنجاح',
        ], 201);
    }

    public function show(Request $request, ServiceRequest $serviceRequest)
    {
        $serviceRequest->load(['creator.profile', 'acceptedBy.profile']);

        $data = $serviceRequest->toArray();

        // Show contact details only if request is accepted and user is involved
        $user = $request->user();
        $showContact = $serviceRequest->status !== 'open'
            && ($user->id === $serviceRequest->created_by || $user->id === $serviceRequest->accepted_by);

        if (!$showContact && $serviceRequest->acceptedBy) {
            $data['accepted_by']['profile']['phone'] = null;
            $data['accepted_by']['profile']['whatsapp'] = null;
        }
        if (!$showContact && $serviceRequest->creator) {
            $profile = $serviceRequest->creator->profile;
            if ($profile && $profile->show_contact_after_accept) {
                $data['creator']['profile']['phone'] = null;
                $data['creator']['profile']['whatsapp'] = null;
            }
        }

        return response()->json([
            'success' => true,
            'data' => $data,
        ]);
    }

    public function update(Request $request, ServiceRequest $serviceRequest)
    {
        if ($serviceRequest->created_by !== $request->user()->id) {
            return response()->json(['success' => false, 'message' => 'غير مصرح لك بتعديل هذا الطلب'], 403);
        }
        if ($serviceRequest->status !== 'open') {
            return response()->json(['success' => false, 'message' => 'لا يمكن تعديل الطلب بعد قبوله'], 422);
        }

        $validated = $request->validate([
            'title' => 'sometimes|string|max:255',
            'description' => 'sometimes|string',
            'city' => 'sometimes|string|max:255',
            'specialty' => 'sometimes|string|max:255',
            'scheduled_at' => 'nullable|date',
            'fee' => 'nullable|numeric|min:0',
        ]);

        $serviceRequest->update($validated);
        $serviceRequest->load(['creator.profile', 'acceptedBy.profile']);

        return response()->json([
            'success' => true,
            'data' => $serviceRequest,
            'message' => 'تم تحديث الطلب بنجاح',
        ]);
    }

    public function accept(Request $request, ServiceRequest $serviceRequest)
    {
        $user = $request->user();

        if ($serviceRequest->created_by === $user->id) {
            return response()->json(['success' => false, 'message' => 'لا يمكنك قبول طلبك الخاص'], 422);
        }

        try {
            DB::transaction(function () use ($serviceRequest, $user) {
                $locked = ServiceRequest::lockForUpdate()->find($serviceRequest->id);

                if ($locked->status !== 'open') {
                    throw new \Exception('تم قبول هذا الطلب من قبل');
                }

                $locked->update([
                    'status' => 'in_progress',
                    'accepted_by' => $user->id,
                    'accepted_at' => now(),
                ]);
            });
        } catch (\Exception $e) {
            return response()->json(['success' => false, 'message' => $e->getMessage()], 422);
        }

        $serviceRequest->refresh()->load(['creator.profile', 'acceptedBy.profile']);

        return response()->json([
            'success' => true,
            'data' => $serviceRequest,
            'message' => 'تم قبول الطلب بنجاح',
        ]);
    }

    public function complete(Request $request, ServiceRequest $serviceRequest)
    {
        $user = $request->user();

        if ($serviceRequest->created_by !== $user->id && $serviceRequest->accepted_by !== $user->id) {
            return response()->json(['success' => false, 'message' => 'غير مصرح لك'], 403);
        }
        if ($serviceRequest->status !== 'in_progress') {
            return response()->json(['success' => false, 'message' => 'الطلب ليس قيد التنفيذ'], 422);
        }

        $serviceRequest->update(['status' => 'completed']);

        return response()->json([
            'success' => true,
            'data' => $serviceRequest,
            'message' => 'تم إتمام الطلب بنجاح',
        ]);
    }

    public function cancel(Request $request, ServiceRequest $serviceRequest)
    {
        $user = $request->user();

        if ($serviceRequest->created_by !== $user->id) {
            return response()->json(['success' => false, 'message' => 'فقط صاحب الطلب يمكنه الإلغاء'], 403);
        }
        if (!in_array($serviceRequest->status, ['open', 'in_progress'])) {
            return response()->json(['success' => false, 'message' => 'لا يمكن إلغاء الطلب في حالته الحالية'], 422);
        }

        $serviceRequest->update(['status' => 'canceled']);

        return response()->json([
            'success' => true,
            'data' => $serviceRequest,
            'message' => 'تم إلغاء الطلب',
        ]);
    }

    public function myRequests(Request $request)
    {
        $requests = ServiceRequest::with(['creator.profile', 'acceptedBy.profile'])
            ->where('created_by', $request->user()->id)
            ->orderBy('created_at', 'desc')
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data' => $requests,
        ]);
    }

    public function myJobs(Request $request)
    {
        $requests = ServiceRequest::with(['creator.profile', 'acceptedBy.profile'])
            ->where('accepted_by', $request->user()->id)
            ->orderBy('accepted_at', 'desc')
            ->paginate(15);

        return response()->json([
            'success' => true,
            'data' => $requests,
        ]);
    }
}
