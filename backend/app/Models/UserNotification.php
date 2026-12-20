<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UserNotification extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'event_id',
        'message',
        'is_read',
    ];

    protected function casts(): array
    {
        return [
            'is_read' => 'boolean',
        ];
    }

    // La notification appartient à un utilisateur.
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // La notification est liée à un événement.
    public function event()
    {
        return $this->belongsTo(Event::class);
    }
}
