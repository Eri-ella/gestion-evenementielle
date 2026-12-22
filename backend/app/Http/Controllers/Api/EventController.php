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

    // Créer un événement (organisateur vérifié).
    public function store(Request $request)
    {
        if (! $request->user()->is_verified) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $data = $request->validate($this->rules(['after:now']));

        // L'organisateur est toujours l'utilisateur connecté, jamais une valeur envoyée.
        $data['organizer_id'] = $request->user()->id;

        $event = Event::create($data);

        return response()->json(['data' => $this->eventData($event, false)], 201);
    }

    // Modifier un événement (propriétaire uniquement).
    public function update(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        if ((int) $event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $event->update($request->validate($this->rules()));

        $isSubscribed = Subscription::where('user_id', $request->user()->id)
            ->where('event_id', $event->id)
            ->exists();

        return response()->json(['data' => $this->eventData($event, $isSubscribed)]);
    }

    // Supprimer un événement (propriétaire uniquement).
    public function destroy(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        if ((int) $event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        // Les abonnements, annonces, notifications et réservations liés sont supprimés en cascade.
        $event->delete();

        return response()->json(['message' => 'Événement supprimé.']);
    }

    // Règles de validation communes à la création et à la modification.
    private function rules(array $dateRules = []): array
    {
        return [
            'title' => ['required', 'string', 'max:200'],
            'description' => ['required', 'string', 'max:5000'],
            'city' => ['required', 'string', 'max:100'],
            'category' => ['required', 'string', 'max:100'],
            'start_date' => ['required', 'date', ...$dateRules],
            'price' => ['required', 'numeric', 'min:0', 'max:99999999'],
            'tickets_available' => ['required', 'integer', 'min:0', 'max:1000000'],
        ];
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
