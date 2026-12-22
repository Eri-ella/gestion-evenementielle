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
        // Filtres invalides (ex. ?date=abc) : 422 au format du contrat.
        $request->validate([
            'date' => ['nullable', 'date'],
            'page' => ['nullable', 'integer', 'min:1'],
        ]);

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

    // Création d'un événement (organisateur vérifié).
    public function store(Request $request)
    {
        $user = $request->user();

        if (! $user->is_verified) {
            return response()->json(['message' => 'Compte organisateur non vérifié.'], 403);
        }

        $event = Event::create($this->validatedData($request) + [
            'organizer_id' => $user->id,
        ]);

        return response()->json([
            'data' => $this->eventData($event, false),
        ], 201);
    }

    // Mise à jour d'un événement (propriétaire uniquement).
    public function update(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        if ((int) $event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $event->update($this->validatedData($request));

        $isSubscribed = Subscription::where('user_id', $request->user()->id)
            ->where('event_id', $event->id)
            ->exists();

        return response()->json([
            'data' => $this->eventData($event, $isSubscribed),
        ]);
    }

    // Suppression d'un événement (propriétaire uniquement).
    public function destroy(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        if ((int) $event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $event->delete();

        return response()->json(['message' => 'Événement supprimé.']);
    }

    // Champs du contrat pour créer ou modifier un événement.
    private function validatedData(Request $request): array
    {
        return $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'description' => ['required', 'string'],
            'city' => ['required', 'string', 'max:255'],
            'category' => ['required', 'string', 'max:255'],
            'start_date' => ['required', 'date'],
            'price' => ['required', 'numeric', 'min:0'],
            'tickets_available' => ['required', 'integer', 'min:0'],
        ]);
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
            // Format du contrat : 2026-12-30T18:00:00Z (toujours en UTC).
            'start_date' => $event->start_date ? $event->start_date->toIso8601ZuluString() : null,
            'price' => (float) $event->price,
            'tickets_available' => (int) $event->tickets_available,
            'organizer_id' => $event->organizer_id,
            'is_subscribed' => $isSubscribed,
        ];
    }
}
