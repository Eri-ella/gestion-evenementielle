<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Agency;

class AgencyController extends Controller
{
    // Agences de retrait des billets.
    public function index()
    {
        $agencies = Agency::orderBy('city')->orderBy('name')->get()->map(fn ($agency) => [
            'id' => $agency->id,
            'name' => $agency->name,
            'city' => $agency->city,
            'address' => $agency->address,
            'phone' => $agency->phone,
        ])->values();

        return response()->json(['data' => $agencies]);
    }
}
