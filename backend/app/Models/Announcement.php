<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Announcement extends Model
{
    use HasFactory;

    protected $fillable = [
        'event_id',
        'title',
        'message',
    ];

    // L'annonce appartient à un événement.
    public function event()
    {
        return $this->belongsTo(Event::class);
    }
}
