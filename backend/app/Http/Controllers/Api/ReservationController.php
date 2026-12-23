<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Mail\TicketsMail;
use App\Models\Event;
use App\Models\Reservation;
use App\Services\Payments\PaymentGateway;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class ReservationController extends Controller
{
    // Réserver des billets : type, paiement simulé, puis remise par email ou en agence.
    public function store(Request $request, $id, PaymentGateway $gateway)
    {
        $validated = $request->validate([
            'quantity' => ['required', 'integer', 'min:1', 'max:50'],
            'ticket_type_id' => ['nullable', 'integer'],
            'payment_method' => ['nullable', 'in:momo,card'],
            'phone' => ['nullable', 'required_if:payment_method,momo', 'string', 'max:30'],
            'delivery_method' => ['nullable', 'in:email,agency'],
            'agency_id' => ['nullable', 'required_if:delivery_method,agency', 'exists:agencies,id'],
        ]);
        $quantity = (int) $validated['quantity'];
        $delivery = $validated['delivery_method'] ?? 'email';

        $reservation = DB::transaction(function () use ($request, $id, $gateway, $validated, $quantity, $delivery) {
            // Verrou sur l'événement : deux achats simultanés ne peuvent pas dépasser le stock.
            $event = Event::lockForUpdate()->find($id);

            if (! $event) {
                return null;
            }

            if ($event->isPast()) {
                $this->fail('event', 'Cet événement est terminé.');
            }

            $type = $event->ensureDefaultTicketType();

            if (! empty($validated['ticket_type_id'])) {
                $type = $event->ticketTypes()->whereKey($validated['ticket_type_id'])->first();

                if (! $type) {
                    $this->fail('ticket_type_id', 'Ce type de billet n\'existe pas pour cet événement.');
                }
            }

            if ($quantity > $type->quantity_available) {
                $this->fail('quantity', 'Stock insuffisant : il reste '.$type->quantity_available.' place(s).');
            }

            $total = (float) $type->price * $quantity;
            $method = 'free';
            $reference = null;

            if ($total > 0) {
                $method = $validated['payment_method'] ?? null;

                if (! $method) {
                    $this->fail('payment_method', 'Choisissez un moyen de paiement.');
                }

                // Simulation : avec un vrai agrégateur, le paiement devra être confirmé hors transaction.
                $result = $gateway->charge($method, $total, $validated['phone'] ?? null);

                if (! $result->success) {
                    $this->fail('payment', $result->message ?? 'Paiement refusé.');
                }

                $reference = $result->reference;
            }

            $type->decrement('quantity_available', $quantity);
            $event->syncFromTicketTypes();

            $reservation = Reservation::create([
                'user_id' => $request->user()->id,
                'event_id' => $event->id,
                'ticket_type_id' => $type->id,
                'quantity' => $quantity,
                'total_price' => $total,
                'status' => 'confirmed',
                'payment_method' => $method,
                'payment_status' => 'paid',
                'payment_reference' => $reference,
                'paid_at' => now(),
                'delivery_method' => $delivery,
                'agency_id' => $delivery === 'agency' ? $validated['agency_id'] : null,
                'pickup_code' => $delivery === 'agency' ? 'RET-'.Str::upper(Str::random(8)) : null,
            ]);

            for ($i = 0; $i < $quantity; $i++) {
                $reservation->tickets()->create([
                    'ticket_type_id' => $type->id,
                    'code' => 'TKT-'.Str::upper(Str::random(12)),
                    'status' => 'valid',
                ]);
            }

            return $reservation;
        });

        if (! $reservation) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        $reservation->load(['event', 'ticketType', 'agency', 'tickets']);

        if ($delivery === 'email') {
            // Un problème d'envoi ne doit pas faire échouer une commande déjà payée.
            try {
                Mail::to($request->user()->email)->send(new TicketsMail($reservation));
            } catch (\Throwable $e) {
                report($e);
            }
        }

        return response()->json([
            'data' => $this->reservationData($reservation),
        ], 201);
    }

    // Réservations de l'utilisateur connecté (les plus récentes d'abord).
    public function myReservations(Request $request)
    {
        $reservations = Reservation::with(['event', 'ticketType', 'agency', 'tickets'])
            ->where('user_id', $request->user()->id)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get()
            ->map(fn($reservation) => $this->reservationData($reservation))
            ->values();

        return response()->json(['data' => $reservations]);
    }

    private function fail(string $field, string $message): never
    {
        throw ValidationException::withMessages([$field => [$message]]);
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
            'ticket_type_id' => $reservation->ticket_type_id,
            'ticket_type_name' => $reservation->ticketType?->name,
            'payment_method' => $reservation->payment_method,
            'payment_status' => $reservation->payment_status,
            'delivery_method' => $reservation->delivery_method,
            'pickup_code' => $reservation->pickup_code,
            'agency' => $reservation->agency?->only(['id', 'name', 'city', 'address', 'phone']),
            'tickets' => $reservation->tickets->map->only(['id', 'code', 'status'])->values(),
            'event_start_date' => $reservation->event?->start_date?->toIso8601ZuluString(),
            'event_is_past' => (bool) $reservation->event?->isPast(),
            'created_at' => $reservation->created_at?->toIso8601ZuluString(),
        ];
    }
}
