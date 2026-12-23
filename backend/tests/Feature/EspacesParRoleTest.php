<?php

namespace Tests\Feature;

use App\Models\Event;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

// Espaces organisateur (tableau de bord) et administrateur (validation, modération).
class EspacesParRoleTest extends TestCase
{
    use RefreshDatabase;

    private function eventOf(User $organizer): Event
    {
        return Event::create([
            'organizer_id' => $organizer->id,
            'title' => 'Concert Live',
            'description' => 'Un grand concert.',
            'city' => 'Cotonou',
            'category' => 'Musique',
            'start_date' => '2027-01-10 20:00:00',
            'price' => 5000,
            'tickets_available' => 10,
        ]);
    }

    public function test_tableau_de_bord_organisateur(): void
    {
        $organizer = User::factory()->create(['role' => 'organizer', 'is_verified' => true]);
        $event = $this->eventOf($organizer);
        $participant = User::factory()->create();

        Sanctum::actingAs($participant);
        $this->postJson("/api/events/{$event->id}/subscribe")->assertCreated();
        $this->postJson("/api/events/{$event->id}/reserve", ['quantity' => 3, 'payment_method' => 'card'])->assertCreated();
        $this->getJson('/api/organizer/dashboard')->assertForbidden();

        Sanctum::actingAs($organizer);
        $response = $this->getJson('/api/organizer/dashboard')
            ->assertOk()
            ->assertJsonPath('data.events_count', 1)
            ->assertJsonPath('data.tickets_sold', 3)
            ->assertJsonPath('data.subscribers_count', 1)
            ->assertJsonPath('data.events.0.tickets_sold', 3);

        $this->assertEquals(15000, $response->json('data.revenue'));
    }

    public function test_admin_valide_et_modere(): void
    {
        $admin = User::factory()->create(['role' => 'admin', 'is_verified' => true]);
        $organizer = User::factory()->create(['role' => 'organizer', 'is_verified' => true]);
        $participant = User::factory()->create();
        $event = $this->eventOf($organizer);
        $payload = [
            'title' => 'Atelier',
            'description' => 'Atelier cuisine.',
            'city' => 'Porto-Novo',
            'category' => 'Cuisine',
            'start_date' => '2027-02-01T10:00:00Z',
            'price' => 3000,
            'tickets_available' => 30,
        ];

        // Seul un administrateur accède à /admin.
        Sanctum::actingAs($organizer);
        $this->getJson('/api/admin/stats')->assertForbidden();

        Sanctum::actingAs($admin);
        $this->getJson('/api/admin/stats')
            ->assertOk()
            ->assertJsonPath('data.organizers_count', 1)
            ->assertJsonPath('data.events_count', 1);
        $this->getJson('/api/admin/users?role=organizer')->assertJsonCount(1, 'data');

        // Un organisateur non validé ne peut plus créer d'événement.
        $this->deleteJson("/api/admin/users/{$organizer->id}/verify")
            ->assertOk()
            ->assertJsonPath('data.is_verified', false);
        Sanctum::actingAs($organizer->fresh());
        $this->postJson('/api/events', $payload)->assertForbidden();

        // Validé à nouveau, il peut créer.
        Sanctum::actingAs($admin);
        $this->postJson("/api/admin/users/{$organizer->id}/verify")
            ->assertOk()
            ->assertJsonPath('data.is_verified', true);
        Sanctum::actingAs($organizer->fresh());
        $this->postJson('/api/events', $payload)->assertCreated();

        // Seuls les organisateurs sont validables.
        Sanctum::actingAs($admin);
        $this->postJson("/api/admin/users/{$participant->id}/verify")->assertStatus(422);

        // Modération des événements.
        $this->getJson('/api/admin/events')->assertJsonCount(2, 'data');
        $this->deleteJson("/api/admin/events/{$event->id}")->assertOk();
        $this->getJson('/api/admin/events')->assertJsonCount(1, 'data');
    }
}
