<?php

use App\Http\Controllers\Api\AgencyController;
use App\Http\Controllers\Api\TicketTypeController;
use Illuminate\Support\Facades\Route;

// Types de billets et agences. Les contrôleurs vérifient que l'événement est bien le vôtre.
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/agencies', [AgencyController::class, 'index']);
    Route::post('/events/{id}/ticket-types', [TicketTypeController::class, 'store']);
    Route::put('/ticket-types/{id}', [TicketTypeController::class, 'update']);
    Route::delete('/ticket-types/{id}', [TicketTypeController::class, 'destroy']);
});
