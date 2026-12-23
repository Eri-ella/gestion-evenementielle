<?php

namespace Tests\Feature;

use App\Models\Event;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

// Parcours de démo : abonnement, réservation, annonce, notification, gestion des événements.
class ParcoursDemoTest extends TestCase
{
    use RefreshDatabase;

    private function organizer(): User
    {
        return User::factory()->create(['role' => 'organizer', 'is_verified' => true]);
    }

    private function eventOf(User $organizer, int $stock = 3): Event
    {
        return Event::create([
            'organizer_id' => $organizer->id,
            'title' => 'Concert Live',
            'description' => 'Un grand concert.',
            'city' => 'Cotonou',
            'category' => 'Musique',
            'start_date' => '2027-01-10 20:00:00',
            'price' => 5000,
            'tickets_available' => $stock,
        ]);
    }

    public function test_abonnement_et_desabonnement(): void
    {
        $event = $this->eventOf($this->organizer());
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/events/{$event->id}/subscribe")
            ->assertCreated()
            ->assertJsonPath('data.is_subscribed', true);
        $this->postJson("/api/events/{$event->id}/subscribe")->assertOk();

        $this->getJson("/api/events/{$event->id}")->assertJsonPath('data.is_subscribed', true);

        $this->deleteJson("/api/events/{$event->id}/subscribe")
            ->assertJsonPath('data.is_subscribed', false);
        $this->getJson("/api/events/{$event->id}")->assertJsonPath('data.is_subscribed', false);
    }

    public function test_reservation_avec_controle_du_stock(): void
    {
        $event = $this->eventOf($this->organizer(), stock: 3);
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/events/{$event->id}/reserve", ['quantity' => 5])
            ->assertStatus(422)
            ->assertJsonValidationErrors('quantity');

        $response = $this->postJson("/api/events/{$event->id}/reserve", ['quantity' => 2, 'payment_method' => 'card'])
            ->assertCreated()
            ->assertJsonPath('data.event_title', 'Concert Live');

        // 10000 ou 10000.0 selon l'encodage JSON : on compare la valeur, pas le type.
        $this->assertEquals(10000, $response->json('data.total_price'));

        $this->assertSame(1, $event->fresh()->tickets_available);
        $this->getJson('/api/my-reservations')->assertJsonCount(1, 'data');
    }

    public function test_annonce_notifie_les_abonnes(): void
    {
        $organizer = $this->organizer();
        $event = $this->eventOf($organizer);
        $participant = User::factory()->create();

        Sanctum::actingAs($participant);
        $this->postJson("/api/events/{$event->id}/subscribe")->assertCreated();

        // Un autre organisateur ne peut pas publier sur cet événement.
        Sanctum::actingAs($this->organizer());
        $this->postJson("/api/events/{$event->id}/announcements", ['title' => 'Test', 'message' => 'Test'])
            ->assertForbidden();

        Sanctum::actingAs($organizer);
        $this->postJson("/api/events/{$event->id}/announcements", [
            'title' => "Changement d'horaire",
            'message' => 'Le concert commence à 19h.',
        ])->assertCreated();

        Sanctum::actingAs($participant);
        $this->getJson("/api/events/{$event->id}/announcements")->assertJsonCount(1, 'data');

        $response = $this->getJson('/api/notifications')
            ->assertJsonCount(1, 'data')
            ->assertJsonPath('data.0.is_read', false);

        $id = $response->json('data.0.id');
        $this->patchJson("/api/notifications/{$id}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);
    }

    public function test_gestion_des_evenements_par_le_proprietaire(): void
    {
        $owner = $this->organizer();
        $payload = [
            'title' => 'Atelier',
            'description' => 'Atelier cuisine.',
            'city' => 'Porto-Novo',
            'category' => 'Cuisine',
            'start_date' => '2027-02-01T10:00:00Z',
            'price' => 3000,
            'tickets_available' => 30,
        ];

        // Un participant ne peut pas créer d'événement.
        Sanctum::actingAs(User::factory()->create());
        $this->postJson('/api/events', $payload)->assertForbidden();

        Sanctum::actingAs($owner);
        $id = $this->postJson('/api/events', $payload)
            ->assertCreated()
            ->assertJsonPath('data.start_date', '2027-02-01T10:00:00Z')
            ->json('data.id');

        $this->putJson("/api/events/{$id}", ['title' => 'Atelier cuisine locale'] + $payload)
            ->assertOk()
            ->assertJsonPath('data.title', 'Atelier cuisine locale');

        // Un autre organisateur ne peut pas supprimer l'événement.
        Sanctum::actingAs($this->organizer());
        $this->deleteJson("/api/events/{$id}")->assertForbidden();

        Sanctum::actingAs($owner);
        $this->deleteJson("/api/events/{$id}")->assertOk();
        $this->getJson("/api/events/{$id}")->assertNotFound();
    }
}
