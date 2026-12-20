<?php

namespace Database\Seeders;

use App\Models\Event;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    // Remplit la base avec les comptes et événements de démo.
    public function run(): void
    {
        // Comptes demandés par le contrat.
        User::create([
            'name' => 'Admin',
            'email' => 'admin@test.com',
            'password' => Hash::make('password'),
            'role' => 'admin',
            'is_verified' => true,
        ]);

        $organizer = User::create([
            'name' => 'Organizer',
            'email' => 'organizer@test.com',
            'password' => Hash::make('password'),
            'role' => 'organizer',
            'is_verified' => true,
        ]);

        User::create([
            'name' => 'Participant',
            'email' => 'participant@test.com',
            'password' => Hash::make('password'),
            'role' => 'participant',
            'is_verified' => false,
        ]);

        // 5 événements de démo (2 villes, 3 catégories).
        $events = [
            [
                'title' => 'Concert Live',
                'description' => 'Un grand concert avec des artistes locaux.',
                'city' => 'Cotonou',
                'category' => 'Musique',
                'start_date' => '2026-12-30 18:00:00',
                'price' => 5000,
                'tickets_available' => 120,
            ],
            [
                'title' => 'Festival Afro Vibes',
                'description' => 'Une soirée festive autour de la musique afro.',
                'city' => 'Cotonou',
                'category' => 'Musique',
                'start_date' => '2027-01-10 20:00:00',
                'price' => 8000,
                'tickets_available' => 200,
            ],
            [
                'title' => 'Conférence Tech Bénin',
                'description' => 'Rencontre autour du numérique et des startups.',
                'city' => 'Cotonou',
                'category' => 'Tech',
                'start_date' => '2027-01-15 09:00:00',
                'price' => 0,
                'tickets_available' => 80,
            ],
            [
                'title' => 'Atelier Cuisine Locale',
                'description' => 'Apprenez à préparer des plats traditionnels.',
                'city' => 'Porto-Novo',
                'category' => 'Cuisine',
                'start_date' => '2027-01-20 14:00:00',
                'price' => 3000,
                'tickets_available' => 30,
            ],
            [
                'title' => 'Meetup Développeurs',
                'description' => 'Échanges entre développeurs sur Laravel et Flutter.',
                'city' => 'Porto-Novo',
                'category' => 'Tech',
                'start_date' => '2027-02-05 16:00:00',
                'price' => 1000,
                'tickets_available' => 50,
            ],
        ];

        foreach ($events as $event) {
            Event::create([
                'organizer_id' => $organizer->id,
                'title' => $event['title'],
                'description' => $event['description'],
                'city' => $event['city'],
                'category' => $event['category'],
                'start_date' => $event['start_date'],
                'price' => $event['price'],
                'tickets_available' => $event['tickets_available'],
            ]);
        }
    }
}
