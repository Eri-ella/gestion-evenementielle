<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Reservation extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'event_id',
        'quantity',
        'total_price',
        'status',
    ];

    protected function casts(): array
    {
        return [
            'quantity' => 'integer',
            'total_price' => 'decimal:2',
        ];
    }

    // La réservation appartient à un utilisateur.
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // La réservation concerne un événement.
    public function event()
    {
        return $this->belongsTo(Event::class);
    }
}
