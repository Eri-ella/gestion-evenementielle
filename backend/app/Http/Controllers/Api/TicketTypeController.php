<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Event;
use App\Models\Reservation;
use App\Models\TicketType;
use Illuminate\Http\Request;
use Illuminate\Validation\ValidationException;

class TicketTypeController extends Controller
{
    // Ajouter un type de billet à mon événement (ex. VIP).
    public function store(Request $request, $id)
    {
        $event = Event::find($id);

        if (! $event) {
            return response()->json(['message' => 'Événement introuvable.'], 404);
        }

        if ((int) $event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        $validated = $this->validated($request);

        // Requêtes sans tri : PostgreSQL refuse un ORDER BY avec max() ou count().
        $existing = TicketType::where('event_id', $event->id);
        $type = $event->ticketTypes()->create($validated + [
            'position' => $existing->exists() ? ((int) $existing->max('position')) + 1 : 0,
        ]);

        $event->syncFromTicketTypes();

        return response()->json(['data' => $this->typeData($type)], 201);
    }

    // Modifier le nom, le prix ou le stock d'un type.
    public function update(Request $request, $id)
    {
        $type = $this->ownedType($request, $id);

        if ($type instanceof \Illuminate\Http\JsonResponse) {
            return $type;
        }

        $type->update($this->validated($request));
        $type->event->syncFromTicketTypes();

        return response()->json(['data' => $this->typeData($type->fresh())]);
    }

    // Supprimer un type : impossible si des billets ont déjà été vendus, ou s'il est le dernier.
    public function destroy(Request $request, $id)
    {
        $type = $this->ownedType($request, $id);

        if ($type instanceof \Illuminate\Http\JsonResponse) {
            return $type;
        }

        if (Reservation::where('ticket_type_id', $type->id)->exists()) {
            throw ValidationException::withMessages([
                'ticket_type' => ['Des billets de ce type ont déjà été vendus : modifiez-le plutôt que de le supprimer.'],
            ]);
        }

        if (TicketType::where('event_id', $type->event_id)->count() <= 1) {
            throw ValidationException::withMessages([
                'ticket_type' => ['Un événement doit garder au moins un type de billet.'],
            ]);
        }

        $event = $type->event;
        $type->delete();
        $event->syncFromTicketTypes();

        return response()->json(['message' => 'Type de billet supprimé.']);
    }

    private function ownedType(Request $request, $id)
    {
        $type = TicketType::with('event')->find($id);

        if (! $type) {
            return response()->json(['message' => 'Type de billet introuvable.'], 404);
        }

        if ((int) $type->event->organizer_id !== (int) $request->user()->id) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        return $type;
    }

    private function validated(Request $request): array
    {
        return $request->validate([
            'name' => ['required', 'string', 'max:60'],
            'description' => ['nullable', 'string', 'max:255'],
            'price' => ['required', 'numeric', 'min:0'],
            'quantity_available' => ['required', 'integer', 'min:0'],
        ]);
    }

    private function typeData(TicketType $type): array
    {
        return [
            'id' => $type->id,
            'event_id' => $type->event_id,
            'name' => $type->name,
            'description' => $type->description,
            'price' => (float) $type->price,
            'tickets_available' => (int) $type->quantity_available,
        ];
    }
}
