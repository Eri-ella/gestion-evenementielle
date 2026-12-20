<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    // TODO (membre A) - liste des notifications de l'utilisateur connecté.
    public function index(Request $request)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }

    // TODO (membre A) - marquer une notification comme lue.
    public function markAsRead(Request $request, $id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }
}
