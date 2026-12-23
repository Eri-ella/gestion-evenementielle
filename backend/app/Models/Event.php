<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Event extends Model
{
    use HasFactory;

    // Colonnes autorisées à l'enregistrement.
    protected $fillable = [
        'organizer_id',
        'title',
        'description',
        'city',
        'category',
        'start_date',
        'end_date',
        'price',
        'tickets_available',
        'image_path',
    ];

    // Conversion automatique des types.
    protected function casts(): array
    {
        return [
            'start_date' => 'datetime',
            'end_date' => 'datetime',
            'price' => 'decimal:2',
            'tickets_available' => 'integer',
        ];
    }

    // L'événement appartient à un organisateur.
    public function organizer()
    {
        return $this->belongsTo(User::class, 'organizer_id');
    }

    // Un événement a plusieurs abonnements.
    public function subscriptions()
    {
        return $this->hasMany(Subscription::class);
    }

    // Un événement a plusieurs annonces.
    public function announcements()
    {
        return $this->hasMany(Announcement::class);
    }

    // Un événement a plusieurs réservations.
    public function reservations()
    {
        return $this->hasMany(Reservation::class);
    }

    // Types de billets, dans l'ordre d'affichage.
    public function ticketTypes()
    {
        return $this->hasMany(TicketType::class)->orderBy('position')->orderBy('id');
    }

    // Terminé : on reste « en cours » jusqu'à la fin du dernier jour.
    public function isPast(): bool
    {
        $end = $this->end_date ?? $this->start_date;

        return $end !== null && $end->copy()->endOfDay()->isPast();
    }

    public function imageUrl(): ?string
    {
        return $this->image_path ? asset('storage/'.$this->image_path) : null;
    }

    // Un événement a toujours au moins un type de billet : on le crée à partir du prix et du stock.
    public function ensureDefaultTicketType(): TicketType
    {
        $type = $this->ticketTypes()->first();

        if ($type) {
            return $type;
        }

        return $this->ticketTypes()->create([
            'name' => 'Standard',
            'price' => $this->price ?? 0,
            'quantity_available' => $this->tickets_available ?? 0,
            'position' => 0,
        ]);
    }

    // Le stock et le prix « à partir de » de l'événement viennent de ses types de billets.
    public function syncFromTicketTypes(): void
    {
        $types = $this->ticketTypes()->get();

        if ($types->isEmpty()) {
            return;
        }

        $this->tickets_available = (int) $types->sum('quantity_available');
        $this->price = (float) $types->map(fn ($type) => (float) $type->price)->min();
        $this->save();
    }
}
