<?php

namespace Database\Seeders;

use App\Models\Agency;
use App\Models\Event;
use App\Models\Reservation;
use App\Models\Ticket;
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

        $participant = User::create([
            'name' => 'Participant',
            'email' => 'participant@test.com',
            'password' => Hash::make('password'),
            'role' => 'participant',
            'is_verified' => false,
        ]);

        // Organisateur non validé : sert à la démo de validation côté administrateur.
        User::create([
            'name' => 'Nouvel Organisateur',
            'email' => 'organizer2@test.com',
            'password' => Hash::make('password'),
            'role' => 'organizer',
            'is_verified' => false,
        ]);

        // Agences de retrait des billets : EXEMPLES à remplacer par les vraies agences.
        $agencies = [
            ['name' => 'Agence Cotonou Centre (exemple)', 'city' => 'Cotonou', 'address' => 'Quartier Ganhi, près du marché Dantokpa', 'phone' => '+229 01 00 00 00 01'],
            ['name' => 'Agence Akpakpa (exemple)', 'city' => 'Cotonou', 'address' => 'Akpakpa, carrefour Missébo', 'phone' => '+229 01 00 00 00 02'],
            ['name' => 'Agence Porto-Novo (exemple)', 'city' => 'Porto-Novo', 'address' => 'Centre-ville, avenue Poincaré', 'phone' => '+229 01 00 00 00 03'],
        ];

        foreach ($agencies as $agency) {
            Agency::create($agency);
        }

        // Vrais événements du Bénin (dates en UTC ; le Bénin est en UTC+1).
        // Prix vérifiés : WeLovEya (pass dès 10 000 FCFA), Chill & Groove (Standard 2 000, VIP 50 000).
        // Les autres prix et tous les stocks sont des valeurs par défaut de démonstration :
        // chaque organisateur fixe ensuite les siens.
        $events = [
            [
                'title' => 'WeLovEya 2026',
                'description' => "5e édition du festival afro-urbain WeLovEya, place de l'Amazone à Cotonou, les 26 et 27 décembre 2026. "
                    ."À l'affiche notamment : Rick Ross (26 décembre), Tiakola (27 décembre), Offset, Olamide, Theodora, Wantché, Singuila et Tayc. "
                    ."Un bracelet électronique sert de billet d'entrée et de moyen de paiement sur place. Horaires à confirmer.",
                'city' => 'Cotonou',
                'category' => 'Musique',
                'start_date' => '2026-12-26 16:00:00',
                'end_date' => '2026-12-27 22:00:00',
                'types' => [
                    ['Standard', 'Pass 2 jours, accès à la zone générale', 10000, 2000],
                    ['Premium', 'Pass 2 jours, zone proche de la scène', 25000, 500],
                    ['VIP', 'Pass 2 jours, espace VIP et bar privé', 50000, 150],
                ],
            ],
            [
                'title' => 'Vodun Days 2027',
                'description' => "4e édition des Vodun Days à Ouidah, du 2 au 9 janvier 2027 : Vodun Sunset (2 janvier, 17h30), Terre sacrée, Feu du ciel, "
                    ."Gardiens de la nuit, Esprits des ancêtres (7 janvier), Grande Cérémonie Vodun (8 janvier) et Voix du patrimoine. "
                    ."Un village du festival est ouvert chaque jour dès 10h, avec des DJ sets le soir.",
                'city' => 'Ouidah',
                'category' => 'Culture',
                'start_date' => '2027-01-02 16:30:00',
                'end_date' => '2027-01-09 22:00:00',
                'types' => [
                    ['Standard', 'Accès aux spectacles et au village du festival', 5000, 1000],
                    ['Premium', 'Places assises réservées', 15000, 300],
                    ['VIP', 'Places privilégiées et accueil dédié', 30000, 100],
                ],
            ],
            [
                'title' => 'Tous à Ouidah 2027',
                'description' => "Première édition du Business Hub « Tous à Ouidah », du 2 au 9 janvier 2027 sur le site Diaspora, face à l'Arène à Ouidah : "
                    ."valorisation du savoir-faire béninois et de l'entrepreneuriat. Accès libre et gratuit.",
                'city' => 'Ouidah',
                'category' => 'Business',
                'start_date' => '2027-01-02 08:00:00',
                'end_date' => '2027-01-09 17:00:00',
                'types' => [
                    ['Accès libre', 'Entrée gratuite, billet nominatif', 0, 500],
                ],
            ],
            [
                'title' => 'Chill & Groove 2026',
                'description' => "Festival « Vibes Republic » présenté par Vitalor : 2 jours, 12 DJs de 7 nationalités, food, jeux et good vibes "
                    ."au Palais des Congrès de Cotonou, les 1er et 2 août 2026. Édition terminée.",
                'city' => 'Cotonou',
                'category' => 'Musique',
                'start_date' => '2026-08-01 16:00:00',
                'end_date' => '2026-08-02 23:00:00',
                'types' => [
                    ['Standard', 'Accès général, par jour', 2000, 0],
                    ['VIP', 'Accès VIP', 50000, 0],
                ],
            ],
            [
                'title' => 'Festichill 6 « Las Favelas Do Brazil »',
                'description' => 'Ambiance brésilienne au Majestic Cinéma de Cotonou, les 18 et 19 juillet 2026. Édition terminée.',
                'city' => 'Cotonou',
                'category' => 'Musique',
                'start_date' => '2026-07-18 15:00:00',
                'end_date' => '2026-07-19 22:00:00',
                'types' => [
                    ['Pass Favela', 'Pass pour les deux jours', 10000, 0],
                ],
            ],
            [
                'title' => 'Cotonou Comedy Festival 2026',
                'description' => "2e édition du festival d'humour africain, du 1er au 6 décembre 2026 à Cotonou et Abomey-Calavi : "
                    ."Tremplin du rire, rencontres de l'humour africain, galas et soirée de clôture au Dôme Sofitel Cotonou Marina le 6 décembre. Édition terminée.",
                'city' => 'Cotonou',
                'category' => 'Humour',
                'start_date' => '2026-12-01 08:00:00',
                'end_date' => '2026-12-06 22:00:00',
                'types' => [
                    ['Standard', 'Soirée de gala', 10000, 0],
                    ['VIP', 'Soirée de gala, places de choix', 30000, 0],
                ],
            ],
        ];

        $created = [];

        foreach ($events as $data) {
            $event = Event::create([
                'organizer_id' => $organizer->id,
                'title' => $data['title'],
                'description' => $data['description'],
                'city' => $data['city'],
                'category' => $data['category'],
                'start_date' => $data['start_date'],
                'end_date' => $data['end_date'],
                'price' => 0,
                'tickets_available' => 0,
            ]);

            foreach ($data['types'] as $position => [$name, $description, $price, $quantity]) {
                $event->ticketTypes()->create([
                    'name' => $name,
                    'description' => $description,
                    'price' => $price,
                    'quantity_available' => $quantity,
                    'position' => $position,
                ]);
            }

            $event->syncFromTicketTypes();
            $created[$data['title']] = $event;
        }

        // Une réservation de démonstration : 2 billets Standard WeLovEya payés par mobile money.
        $weloveya = $created['WeLovEya 2026'];
        $standard = $weloveya->ticketTypes()->first();
        $standard->decrement('quantity_available', 2);
        $weloveya->syncFromTicketTypes();

        $reservation = Reservation::create([
            'user_id' => $participant->id,
            'event_id' => $weloveya->id,
            'ticket_type_id' => $standard->id,
            'quantity' => 2,
            'total_price' => 20000,
            'status' => 'confirmed',
            'payment_method' => 'momo',
            'payment_status' => 'paid',
            'payment_reference' => 'SIM-DEMO000001',
            'paid_at' => now(),
            'delivery_method' => 'email',
        ]);

        foreach (['WLE2026DM01', 'WLE2026DM02'] as $code) {
            Ticket::create([
                'reservation_id' => $reservation->id,
                'ticket_type_id' => $standard->id,
                'code' => $code,
            ]);
        }
    }
}
