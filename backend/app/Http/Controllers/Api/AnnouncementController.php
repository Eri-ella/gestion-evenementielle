<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Announcement;
use App\Models\Event;
use App\Models\Subscription;
use App\Models\UserNotification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AnnouncementController extends Controller
{
    // Liste des annonces d'un événement (la plus récente en premier).
    public function index($id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        $announcements = $event->announcements()->latest()->latest('id')->get();

        return response()->json([
            'data' => $announcements->map(fn ($item) => $this->announcementData($item))->values(),
        ]);
    }

    // Créer une annonce (propriétaire) et notifier les abonnés.
    public function store(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        // Seul l'organisateur de cet événement peut publier une annonce.
        if ((int) $event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $data = $request->validate([
            'title' => ['required', 'string', 'max:200'],
            'message' => ['required', 'string', 'max:2000'],
        ]);

        // Transaction : l'annonce et les notifications sont créées ensemble, ou pas du tout.
        $announcement = DB::transaction(function () use ($event, $data) {
            $announcement = Announcement::create([
                'event_id' => $event->id,
                'title' => $data['title'],
                'message' => $data['message'],
            ]);

            $userIds = Subscription::where('event_id', $event->id)->pluck('user_id');

            foreach ($userIds as $userId) {
                UserNotification::create([
                    'user_id' => $userId,
                    'event_id' => $event->id,
                    'message' => 'Nouvelle annonce : '.$data['title'],
                    'is_read' => false,
                ]);
            }

            return $announcement;
        });

        return response()->json(['data' => $this->announcementData($announcement)], 201);
    }

    // Format commun pour une annonce (voir docs/API_CONTRAT.md).
    private function announcementData(Announcement $announcement): array
    {
        return [
            'id' => $announcement->id,
            'event_id' => (int) $announcement->event_id,
            'title' => $announcement->title,
            'message' => $announcement->message,
            'created_at' => $announcement->created_at?->toIso8601String(),
        ];
    }
}
