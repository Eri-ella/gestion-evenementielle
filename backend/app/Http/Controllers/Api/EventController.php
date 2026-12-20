<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Event;
use App\Models\Subscription;
use Illuminate\Http\Request;

class EventController extends Controller
{
    // Liste des événements avec filtres et pagination.
    public function index(Request $request)
    {
        $query = Event::query();

        // Filtre par ville.
        if ($request->filled('city')) {
            $query->where('city', $request->query('city'));
        }

        // Filtre par catégorie.
        if ($request->filled('category')) {
            $query->where('category', $request->query('category'));
        }

        // Filtre par date (jour).
        if ($request->filled('date')) {
            $query->whereDate('start_date', $request->query('date'));
        }

        $events = $query->orderBy('start_date', 'asc')->paginate(10);

        $user = $request->user();

        // On récupère les ids des événements auxquels l'utilisateur est abonné.
        $subscribedIds = [];
        if ($user) {
            $subscribedIds = Subscription::where('user_id', $user->id)
                ->pluck('event_id')
                ->toArray();
        }

        $data = $events->getCollection()->map(function ($event) use ($subscribedIds) {
            return $this->eventData($event, in_array($event->id, $subscribedIds));
        })->values();

        return response()->json([
            'data' => $data,
            'meta' => [
                'current_page' => $events->currentPage(),
                'last_page' => $events->lastPage(),
                'total' => $events->total(),
            ],
        ]);
    }

    // Détail d'un événement.
    public function show(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json([
                'message' => 'Événement introuvable.',
            ], 404);
        }

        $user = $request->user();
        $isSubscribed = false;

        if ($user) {
            $isSubscribed = Subscription::where('user_id', $user->id)
                ->where('event_id', $event->id)
                ->exists();
        }

        return response()->json([
            'data' => $this->eventData($event, $isSubscribed),
        ]);
    }

    // TODO (membre A) - création d'un événement (organizer vérifié).
    public function store(Request $request)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }

    // TODO (membre A) - mise à jour d'un événement (propriétaire).
    public function update(Request $request, $id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }

    // TODO (membre A) - suppression d'un événement (propriétaire).
    public function destroy($id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }

    // Format commun pour un événement.
    private function eventData(Event $event, bool $isSubscribed): array
    {
        return [
            'id' => $event->id,
            'title' => $event->title,
            'description' => $event->description,
            'city' => $event->city,
            'category' => $event->category,
            'start_date' => $event->start_date ? $event->start_date->toIso8601String() : null,
            'price' => (float) $event->price,
            'tickets_available' => (int) $event->tickets_available,
            'organizer_id' => $event->organizer_id,
            'is_subscribed' => $isSubscribed,
        ];
    }
}
