<?php

namespace Tests\Feature;

use App\Models\Event;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class SubscriptionTest extends TestCase
{
    use RefreshDatabase;

    private function createEvent(): Event
    {
        return Event::create([
            'organizer_id' => User::factory()->create(['role' => 'organizer'])->id,
            'title' => 'Concert Live',
            'description' => 'Test',
            'city' => 'Cotonou',
            'category' => 'Musique',
            'start_date' => now()->addWeek(),
            'price' => 5000,
            'tickets_available' => 10,
        ]);
    }

    public function test_abonnement_puis_desabonnement(): void
    {
        $event = $this->createEvent();
        $user = User::factory()->create(['role' => 'participant']);
        Sanctum::actingAs($user);
        $url = "/api/events/{$event->id}/subscribe";

        $this->postJson($url)->assertCreated()->assertJsonPath('data.is_subscribed', true);
        $this->postJson($url)->assertOk();
        $this->assertDatabaseCount('subscriptions', 1);

        $this->deleteJson($url)->assertOk()->assertJsonPath('data.is_subscribed', false);
        $this->deleteJson($url)->assertOk();
        $this->assertDatabaseCount('subscriptions', 0);
    }

    public function test_evenement_introuvable(): void
    {
        Sanctum::actingAs(User::factory()->create(['role' => 'participant']));

        $this->postJson('/api/events/999/subscribe')->assertNotFound();
        $this->deleteJson('/api/events/999/subscribe')->assertNotFound();
    }

    public function test_connexion_obligatoire(): void
    {
        $this->postJson('/api/events/1/subscribe')->assertUnauthorized();
        $this->deleteJson('/api/events/1/subscribe')->assertUnauthorized();
    }
}
