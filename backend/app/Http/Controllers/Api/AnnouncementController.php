<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class AnnouncementController extends Controller
{
    // TODO (membre A) - liste des annonces d'un événement.
    public function index($id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }

    // TODO (membre A) - créer une annonce (propriétaire) + notifier abonnés.
    public function store(Request $request, $id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }
}
