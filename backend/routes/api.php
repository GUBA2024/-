<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\ServiceRequestController;
use Illuminate\Support\Facades\Route;

// Auth routes
Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
    Route::post('/logout', [AuthController::class, 'logout'])->middleware('auth:sanctum');
});

Route::middleware('auth:sanctum')->group(function () {
    // Current user
    Route::get('/me', [AuthController::class, 'me']);

    // Profile
    Route::get('/profile/me', [ProfileController::class, 'show']);
    Route::put('/profile/me', [ProfileController::class, 'update']);

    // Service Requests
    Route::get('/requests', [ServiceRequestController::class, 'index']);
    Route::post('/requests', [ServiceRequestController::class, 'store']);
    Route::get('/requests/my', [ServiceRequestController::class, 'myRequests']);
    Route::get('/requests/jobs', [ServiceRequestController::class, 'myJobs']);
    Route::get('/requests/{serviceRequest}', [ServiceRequestController::class, 'show']);
    Route::put('/requests/{serviceRequest}', [ServiceRequestController::class, 'update']);
    Route::post('/requests/{serviceRequest}/accept', [ServiceRequestController::class, 'accept']);
    Route::post('/requests/{serviceRequest}/complete', [ServiceRequestController::class, 'complete']);
    Route::post('/requests/{serviceRequest}/cancel', [ServiceRequestController::class, 'cancel']);
});
