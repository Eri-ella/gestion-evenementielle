<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Announcement;
use App\Models\Event;
use App\Models\UserNotification;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

class AnnouncementController extends Controller
{
    // Liste des annonces d'un événement (les plus récentes d'abord).
    public function index($id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        $announcements = $event->announcements()
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get()
            ->map(fn($announcement) => $this->announcementData($announcement))
            ->values();

        return response()->json(['data' => $announcements]);
    }

    // Créer une annonce (propriétaire de l'événement) et notifier chaque abonné.
    public function store(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        if ((int) $event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $validated = $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'message' => ['required', 'string'],
            'image' => ['nullable', 'image', 'max:4096'],
        ]);

        $imagePath = $request->hasFile('image')
            ? $request->file('image')->store('announcements', 'public')
            : null;

        $announcement = DB::transaction(function () use ($event, $validated, $imagePath) {
            $announcement = Announcement::create([
                'event_id' => $event->id,
                'title' => $validated['title'],
                'message' => $validated['message'],
                'image_path' => $imagePath,
            ]);

            // Une notification par abonné (la colonne message est limitée à 255 caractères).
            $text = Str::limit('Nouvelle annonce « ' . $event->title . ' » : ' . $validated['title'], 250);
            $now = now();

            $rows = $event->subscriptions()
                ->pluck('user_id')
                ->map(fn($userId) => [
                    'user_id' => $userId,
                    'event_id' => $event->id,
                    'message' => $text,
                    'is_read' => false,
                    'created_at' => $now,
                    'updated_at' => $now,
                ])
                ->all();

            if ($rows) {
                UserNotification::insert($rows);
            }

            return $announcement;
        });

        return response()->json([
            'data' => $this->announcementData($announcement),
        ], 201);
    }

    // Modifier une annonce (propriétaire de l'événement). Les abonnés ne sont pas re-notifiés.
    public function update(Request $request, $id)
    {
        $announcement = Announcement::find($id);

        if (! $announcement) {
            return response()->json(['message' => 'Annonce introuvable.'], 404);
        }

        if (! $this->ownsAnnouncement($request, $announcement)) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $validated = $request->validate([
            'title' => ['required', 'string', 'max:255'],
            'message' => ['required', 'string'],
            'image' => ['nullable', 'image', 'max:4096'],
        ]);

        $oldImage = null;
        $announcement->title = $validated['title'];
        $announcement->message = $validated['message'];

        if ($request->hasFile('image')) {
            $oldImage = $announcement->image_path;
            $announcement->image_path = $request->file('image')->store('announcements', 'public');
        }

        $announcement->save();

        if ($oldImage) {
            Storage::disk('public')->delete($oldImage);
        }

        return response()->json(['data' => $this->announcementData($announcement)]);
    }

    // Supprimer une annonce et son affiche (propriétaire de l'événement).
    public function destroy(Request $request, $id)
    {
        $announcement = Announcement::find($id);

        if (! $announcement) {
            return response()->json(['message' => 'Annonce introuvable.'], 404);
        }

        if (! $this->ownsAnnouncement($request, $announcement)) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $image = $announcement->image_path;
        $announcement->delete();

        if ($image) {
            Storage::disk('public')->delete($image);
        }

        return response()->json(['message' => 'Annonce supprimée.']);
    }

    private function ownsAnnouncement(Request $request, Announcement $announcement): bool
    {
        $event = Event::find($announcement->event_id);

        return $event && (int) $event->organizer_id === (int) $request->user()->id;
    }

    // Format commun pour une annonce.
    private function announcementData(Announcement $announcement): array
    {
        return [
            'id' => $announcement->id,
            'event_id' => $announcement->event_id,
            'title' => $announcement->title,
            'message' => $announcement->message,
            'image_url' => $announcement->image_path ? asset('storage/' . $announcement->image_path) : null,
            'created_at' => $announcement->created_at?->toIso8601ZuluString(),
        ];
    }
}
