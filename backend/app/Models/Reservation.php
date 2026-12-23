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
        'ticket_type_id',
        'payment_method',
        'payment_status',
        'payment_reference',
        'paid_at',
        'delivery_method',
        'agency_id',
        'pickup_code',
    ];

    protected function casts(): array
    {
        return [
            'quantity' => 'integer',
            'total_price' => 'decimal:2',
            'paid_at' => 'datetime',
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

    public function ticketType()
    {
        return $this->belongsTo(TicketType::class);
    }

    public function agency()
    {
        return $this->belongsTo(Agency::class);
    }

    public function tickets()
    {
        return $this->hasMany(Ticket::class);
    }
}
