<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Subscription extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'event_id',
    ];

    // L'abonnement appartient à un utilisateur.
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // L'abonnement concerne un événement.
    public function event()
    {
        return $this->belongsTo(Event::class);
    }
}
