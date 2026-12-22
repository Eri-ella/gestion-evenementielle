<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Event;
use App\Models\Reservation;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class ReservationController extends Controller
{
    // Réserver des billets (participant) avec contrôle du stock.
    public function store(Request $request, $id)
    {
        $validated = $request->validate([
            'quantity' => ['required', 'integer', 'min:1'],
        ]);
        $quantity = (int) $validated['quantity'];

        $reservation = DB::transaction(function () use ($request, $id, $quantity) {
            // Verrou sur la ligne : deux réservations simultanées ne peuvent pas dépasser le stock.
            $event = Event::lockForUpdate()->find($id);

            if (! $event) {
                return null;
            }

            if ($quantity > $event->tickets_available) {
                throw ValidationException::withMessages([
                    'quantity' => ['Stock insuffisant : il reste ' . $event->tickets_available . ' place(s).'],
                ]);
            }

            $event->decrement('tickets_available', $quantity);

            return Reservation::create([
                'user_id' => $request->user()->id,
                'event_id' => $event->id,
                'quantity' => $quantity,
                'total_price' => (float) $event->price * $quantity,
                'status' => 'confirmed',
            ])->load('event');
        });

        if (! $reservation) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        return response()->json([
            'data' => $this->reservationData($reservation),
        ], 201);
    }

    // Réservations de l'utilisateur connecté (les plus récentes d'abord).
    public function myReservations(Request $request)
    {
        $reservations = Reservation::with('event')
            ->where('user_id', $request->user()->id)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get()
            ->map(fn($reservation) => $this->reservationData($reservation))
            ->values();

        return response()->json(['data' => $reservations]);
    }

    // Format commun pour une réservation.
    private function reservationData(Reservation $reservation): array
    {
        return [
            'id' => $reservation->id,
            'event_id' => $reservation->event_id,
            'event_title' => $reservation->event?->title,
            'quantity' => (int) $reservation->quantity,
            'total_price' => (float) $reservation->total_price,
            'status' => $reservation->status,
            'created_at' => $reservation->created_at?->toIso8601ZuluString(),
        ];
    }
}
