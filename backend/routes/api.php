<?php

use App\Http\Controllers\Api\AdminController;
use App\Http\Controllers\Api\AnnouncementController;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\EventController;
use App\Http\Controllers\Api\NotificationController;
use App\Http\Controllers\Api\OrganizerController;
use App\Http\Controllers\Api\ReservationController;
use App\Http\Controllers\Api\SubscriptionController;
use Illuminate\Support\Facades\Route;

// Routes publiques (pas besoin d'être connecté).
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

// Routes accessibles à tout utilisateur connecté.
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);

    Route::get('/events', [EventController::class, 'index']);
    Route::get('/events/{id}', [EventController::class, 'show']);

    Route::post('/events/{id}/subscribe', [SubscriptionController::class, 'store']);
    Route::delete('/events/{id}/subscribe', [SubscriptionController::class, 'destroy']);

    Route::get('/events/{id}/announcements', [AnnouncementController::class, 'index']);

    Route::get('/notifications', [NotificationController::class, 'index']);
    Route::patch('/notifications/{id}/read', [NotificationController::class, 'markAsRead']);

    Route::get('/my-reservations', [ReservationController::class, 'myReservations']);

    // Routes réservées aux organisateurs vérifiés.
    Route::middleware('role:organizer')->group(function () {
        Route::post('/events', [EventController::class, 'store']);
        Route::put('/events/{id}', [EventController::class, 'update']);
        Route::delete('/events/{id}', [EventController::class, 'destroy']);
        Route::post('/events/{id}/announcements', [AnnouncementController::class, 'store']);
        Route::get('/organizer/dashboard', [OrganizerController::class, 'dashboard']);
    });

    // Routes réservées aux administrateurs.
    Route::middleware('role:admin')->prefix('admin')->group(function () {
        Route::get('/stats', [AdminController::class, 'stats']);
        Route::get('/users', [AdminController::class, 'users']);
        Route::post('/users/{id}/verify', [AdminController::class, 'verify']);
        Route::delete('/users/{id}/verify', [AdminController::class, 'unverify']);
        Route::get('/events', [AdminController::class, 'events']);
        Route::delete('/events/{id}', [AdminController::class, 'destroyEvent']);
    });

    // Routes réservées aux participants.
    Route::middleware('role:participant')->group(function () {
        Route::post('/events/{id}/reserve', [ReservationController::class, 'store']);
    });
});
require __DIR__ . '/billets.php';