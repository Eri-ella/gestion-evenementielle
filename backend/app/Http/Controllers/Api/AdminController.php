<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Event;
use App\Models\Reservation;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class AdminController extends Controller
{
    // Chiffres globaux de la plateforme.
    public function stats()
    {
        $confirmed = fn () => Reservation::where('status', 'confirmed');

        return response()->json([
            'data' => [
                'users_count' => User::count(),
                'participants_count' => User::where('role', 'participant')->count(),
                'organizers_count' => User::where('role', 'organizer')->count(),
                'pending_organizers_count' => User::where('role', 'organizer')
                    ->where('is_verified', false)
                    ->count(),
                'events_count' => Event::count(),
                'reservations_count' => $confirmed()->count(),
                'tickets_sold' => (int) $confirmed()->sum('quantity'),
                'revenue' => (float) $confirmed()->sum('total_price'),
            ],
        ]);
    }

    // Liste des utilisateurs, filtrable par rôle (?role=organizer).
    public function users(Request $request)
    {
        $request->validate([
            'role' => ['nullable', 'in:admin,organizer,participant'],
        ]);

        $users = User::query()
            ->when($request->filled('role'), fn ($query) => $query->where('role', $request->query('role')))
            ->orderBy('id')
            ->get()
            ->map(fn ($user) => $this->userData($user))
            ->values();

        return response()->json(['data' => $users]);
    }

    // Valider un organisateur : il peut alors créer des événements.
    public function verify($id)
    {
        return $this->setVerified($id, true);
    }

    // Retirer la validation d'un organisateur.
    public function unverify($id)
    {
        return $this->setVerified($id, false);
    }

    // Tous les événements avec leur organisateur et leurs ventes (modération).
    public function events()
    {
        $events = Event::with('organizer:id,name')
            ->orderBy('start_date')
            ->get();

        $sales = Reservation::where('status', 'confirmed')
            ->selectRaw('event_id, SUM(quantity) as sold')
            ->groupBy('event_id')
            ->get()
            ->keyBy('event_id');

        $rows = $events->map(fn ($event) => [
            'id' => $event->id,
            'title' => $event->title,
            'city' => $event->city,
            'start_date' => $event->start_date?->toIso8601ZuluString(),
            'price' => (float) $event->price,
            'tickets_available' => (int) $event->tickets_available,
            'tickets_sold' => (int) ($sales->get($event->id)?->sold ?? 0),
            'organizer_id' => $event->organizer_id,
            'organizer_name' => $event->organizer?->name,
        ])->values();

        return response()->json(['data' => $rows]);
    }

    // Supprimer n'importe quel événement (modération).
    public function destroyEvent($id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        $event->delete();

        return response()->json(['message' => 'Événement supprimé.']);
    }

    private function setVerified($id, bool $verified)
    {
        $user = User::find($id);

        if (! $user) {
            return response()->json(['message' => 'Utilisateur introuvable.'], 404);
        }

        if ($user->role !== 'organizer') {
            throw ValidationException::withMessages([
                'role' => ['Seuls les organisateurs peuvent être validés.'],
            ]);
        }

        $user->is_verified = $verified;
        $user->save();

        return response()->json(['data' => $this->userData($user)]);
    }

    // Format commun pour un utilisateur.
    private function userData(User $user): array
    {
        return [
            'id' => $user->id,
            'name' => $user->name,
            'email' => $user->email,
            'role' => $user->role,
            'is_verified' => (bool) $user->is_verified,
            'created_at' => $user->created_at?->toIso8601ZuluString(),
        ];
    }
}
