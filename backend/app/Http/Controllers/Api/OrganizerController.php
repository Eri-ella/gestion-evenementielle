<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Event;
use App\Models\Reservation;
use Illuminate\Http\Request;

class OrganizerController extends Controller
{
    // Tableau de bord : chiffres de mes événements (billets vendus, revenus, abonnés).
    public function dashboard(Request $request)
    {
        $events = Event::where('organizer_id', $request->user()->id)
            ->withCount('subscriptions')
            ->orderBy('start_date')
            ->get();

        // Ventes par événement (réservations confirmées uniquement).
        $sales = Reservation::whereIn('event_id', $events->pluck('id'))
            ->where('status', 'confirmed')
            ->selectRaw('event_id, SUM(quantity) as sold, SUM(total_price) as revenue')
            ->groupBy('event_id')
            ->get()
            ->keyBy('event_id');

        $rows = $events->map(function ($event) use ($sales) {
            $sale = $sales->get($event->id);

            return [
                'id' => $event->id,
                'title' => $event->title,
                'city' => $event->city,
                'start_date' => $event->start_date?->toIso8601ZuluString(),
                'tickets_available' => (int) $event->tickets_available,
                'tickets_sold' => (int) ($sale?->sold ?? 0),
                'revenue' => (float) ($sale?->revenue ?? 0),
                'subscribers_count' => (int) $event->subscriptions_count,
            ];
        })->values();

        return response()->json([
            'data' => [
                'events_count' => $rows->count(),
                'tickets_sold' => $rows->sum('tickets_sold'),
                'revenue' => (float) $rows->sum('revenue'),
                'subscribers_count' => $rows->sum('subscribers_count'),
                'events' => $rows,
            ],
        ]);
    }
}
