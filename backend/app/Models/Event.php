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
        'price',
        'tickets_available',
    ];

    // Conversion automatique des types.
    protected function casts(): array
    {
        return [
            'start_date' => 'datetime',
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
}
