<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class SubscriptionController extends Controller
{
    // TODO (membre A) - s'abonner à un événement.
    public function store(Request $request, $id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }

    // TODO (membre A) - se désabonner d'un événement.
    public function destroy($id)
    {
        return response()->json(['message' => 'Not implemented'], 501);
    }
}
