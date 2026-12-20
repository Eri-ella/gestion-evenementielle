<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Symfony\Component\HttpFoundation\Response;

class RoleMiddleware
{
    // Vérifie que l'utilisateur connecté a le bon rôle.
    public function handle(Request $request, Closure $next, string $role): Response
    {
        $user = $request->user();

        // Si pas connecté ou mauvais rôle, on bloque.
        if (! $user || $user->role !== $role) {
            return response()->json(['message' => 'Accès interdit.'], 403);
        }

        return $next($request);
    }
}
