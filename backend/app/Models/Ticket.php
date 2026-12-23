<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Ticket extends Model
{
    protected $fillable = ['reservation_id', 'ticket_type_id', 'code', 'status'];

    public function reservation()
    {
        return $this->belongsTo(Reservation::class);
    }
}
