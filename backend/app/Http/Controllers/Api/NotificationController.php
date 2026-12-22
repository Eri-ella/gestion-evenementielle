<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\UserNotification;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    // Liste des notifications de l'utilisateur connecté (la plus récente en premier).
    public function index(Request $request)
    {
        $notifications = $request->user()->notifications()->latest()->latest('id')->get();

        return response()->json([
            'data' => $notifications->map(fn ($item) => $this->notificationData($item))->values(),
        ]);
    }

    // Marquer une notification comme lue.
    public function markAsRead(Request $request, $id)
    {
        // On cherche uniquement parmi les notifications de l'utilisateur connecté.
        $notification = $request->user()->notifications()->find($id);

        if (! $notification) {
            return response()->json(['message' => 'Notification introuvable.'], 404);
        }

        $notification->update(['is_read' => true]);

        return response()->json(['data' => $this->notificationData($notification)]);
    }

    // Format commun pour une notification (voir docs/API_CONTRAT.md).
    private function notificationData(UserNotification $notification): array
    {
        return [
            'id' => $notification->id,
            'event_id' => (int) $notification->event_id,
            'message' => $notification->message,
            'is_read' => $notification->is_read,
            'created_at' => $notification->created_at?->toIso8601String(),
        ];
    }
}
