<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\UserNotification;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    // Notifications de l'utilisateur connecté (les plus récentes d'abord).
    public function index(Request $request)
    {
        $notifications = UserNotification::where('user_id', $request->user()->id)
            ->orderByDesc('created_at')
            ->orderByDesc('id')
            ->get()
            ->map(fn($notification) => $this->notificationData($notification))
            ->values();

        return response()->json(['data' => $notifications]);
    }

    // Marquer une de ses notifications comme lue.
    public function markAsRead(Request $request, $id)
    {
        // On cherche parmi SES notifications : celle d'un autre utilisateur donne un 404.
        $notification = UserNotification::where('user_id', $request->user()->id)
            ->where('id', $id)
            ->first();

        if (! $notification) {
            return response()->json(['message' => 'Notification introuvable.'], 404);
        }

        $notification->update(['is_read' => true]);

        return response()->json([
            'data' => $this->notificationData($notification),
        ]);
    }

    // Format commun pour une notification.
    private function notificationData(UserNotification $notification): array
    {
        return [
            'id' => $notification->id,
            'event_id' => $notification->event_id,
            'message' => $notification->message,
            'is_read' => (bool) $notification->is_read,
            'created_at' => $notification->created_at?->toIso8601ZuluString(),
        ];
    }
}
