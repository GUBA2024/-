<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class ProfileController extends Controller
{
    public function show(Request $request)
    {
        $user = $request->user()->load('profile');

        return response()->json([
            'success' => true,
            'data' => [
                'user' => $user,
                'profile' => $user->profile,
            ],
        ]);
    }

    public function update(Request $request)
    {
        $validated = $request->validate([
            'name' => 'sometimes|string|min:2|max:255',
            'city' => 'sometimes|nullable|string|max:255',
            'bio' => 'sometimes|nullable|string|max:1000',
            'years_experience' => 'sometimes|nullable|integer|min:0|max:60',
            'phone' => 'sometimes|nullable|string|max:20',
            'whatsapp' => 'sometimes|nullable|string|max:20',
            'show_contact_after_accept' => 'sometimes|boolean',
        ]);

        $user = $request->user();

        if (isset($validated['name'])) {
            $user->update(['name' => $validated['name']]);
        }

        $profileData = array_filter(
            array_intersect_key($validated, array_flip([
                'city', 'bio', 'years_experience', 'phone', 'whatsapp', 'show_contact_after_accept',
            ])),
            fn($v) => !is_null($v) || array_key_exists(array_search($v, $validated), $validated)
        );

        $profileFields = ['city', 'bio', 'years_experience', 'phone', 'whatsapp', 'show_contact_after_accept'];
        $profileData = array_intersect_key($validated, array_flip($profileFields));

        if (!empty($profileData)) {
            $user->profile()->updateOrCreate(['user_id' => $user->id], $profileData);
        }

        $user->load('profile');

        return response()->json([
            'success' => true,
            'data' => [
                'user' => $user,
                'profile' => $user->profile,
            ],
            'message' => 'تم تحديث الملف الشخصي بنجاح',
        ]);
    }
}
