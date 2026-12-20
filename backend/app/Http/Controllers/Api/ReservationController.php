<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class ReservationController extends Controller
{
    // TODO (membre C) - réserver des billets (participant).
    public function store(Request $request, $id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }

    // TODO (membre C) - voir mes réservations.
    public function myReservations(Request $request)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }
}
