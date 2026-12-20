<?php

namespace App\Models;

// use Illuminate\Contracts\Auth\MustVerifyEmail;
use Database\Factories\UserFactory;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    /** @use HasFactory<UserFactory> */
    use HasApiTokens, HasFactory, Notifiable;

    // Colonnes qu'on peut remplir en création/mise à jour.
    protected $fillable = [
        'name',
        'email',
        'password',
        'role',
        'is_verified',
    ];

    // Colonnes cachées quand on renvoie l'utilisateur en JSON.
    protected $hidden = [
        'password',
        'remember_token',
    ];

    /**
     * Get the attributes that should be cast.
     *
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'email_verified_at' => 'datetime',
            'password' => 'hashed',
            'is_verified' => 'boolean',
        ];
    }

    // Un organisateur peut créer plusieurs événements.
    public function events()
    {
        return $this->hasMany(Event::class, 'organizer_id');
    }

    // Un utilisateur peut s'abonner à plusieurs événements.
    public function subscriptions()
    {
        return $this->hasMany(Subscription::class);
    }

    // Un utilisateur reçoit plusieurs notifications.
    public function notifications()
    {
        return $this->hasMany(UserNotification::class);
    }

    // Un utilisateur peut faire plusieurs réservations.
    public function reservations()
    {
        return $this->hasMany(Reservation::class);
    }
}
