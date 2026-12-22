<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Event;
use App\Models\Subscription;
use Illuminate\Http\Request;

class SubscriptionController extends Controller
{
    // S'abonner à un événement.
    public function store(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        // firstOrCreate évite les doublons si l'utilisateur est déjà abonné.
        $subscription = Subscription::firstOrCreate([
            'user_id' => $request->user()->id,
            'event_id' => $event->id,
        ]);

        return response()->json([
            'data' => ['event_id' => $event->id, 'is_subscribed' => true],
        ], $subscription->wasRecentlyCreated ? 201 : 200);
    }

    // Se désabonner d'un événement.
    public function destroy(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        // On ne supprime que l'abonnement de l'utilisateur connecté.
        Subscription::where('user_id', $request->user()->id)
            ->where('event_id', $event->id)
            ->delete();

        return response()->json([
            'data' => ['event_id' => $event->id, 'is_subscribed' => false],
        ]);
    }
}
