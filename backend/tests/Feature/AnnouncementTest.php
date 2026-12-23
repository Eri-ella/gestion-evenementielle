<?php

namespace Tests\Feature;

use App\Models\Event;
use App\Models\Subscription;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AnnouncementTest extends TestCase
{
    use RefreshDatabase;

    private function createUser(string $role): User
    {
        return User::factory()->create(['role' => $role]);
    }

    private function createEvent(User $organizer): Event
    {
        return Event::create([
            'organizer_id' => $organizer->id,
            'title' => 'Concert Live',
            'description' => 'Test',
            'city' => 'Cotonou',
            'category' => 'Musique',
            'start_date' => now()->addWeek(),
            'price' => 5000,
            'tickets_available' => 10,
        ]);
    }

    public function test_annonce_notifie_seulement_les_abonnes(): void
    {
        $organizer = $this->createUser('organizer');
        $event = $this->createEvent($organizer);
        $subscriber = $this->createUser('participant');
        $other = $this->createUser('participant');
        Subscription::create(['user_id' => $subscriber->id, 'event_id' => $event->id]);

        Sanctum::actingAs($organizer);
        $url = "/api/events/{$event->id}/announcements";
        $this->postJson($url, ['title' => 'Horaire', 'message' => 'Début à 19h.'])
            ->assertCreated()
            ->assertJsonPath('data.title', 'Horaire');
        $this->getJson($url)->assertOk()->assertJsonCount(1, 'data');
        $this->assertDatabaseCount('user_notifications', 1);

        Sanctum::actingAs($other);
        $this->getJson('/api/notifications')->assertOk()->assertJsonCount(0, 'data');

        Sanctum::actingAs($subscriber);
        $id = $this->getJson('/api/notifications')
            ->assertOk()
            ->assertJsonPath('data.0.message', 'Nouvelle annonce « Concert Live » : Horaire')
            ->assertJsonPath('data.0.is_read', false)
            ->json('data.0.id');
        $this->patchJson("/api/notifications/{$id}/read")
            ->assertOk()
            ->assertJsonPath('data.is_read', true);

        // Un autre utilisateur ne peut pas toucher à cette notification.
        Sanctum::actingAs($other);
        $this->patchJson("/api/notifications/{$id}/read")->assertNotFound();
    }

    public function test_seul_le_proprietaire_peut_publier(): void
    {
        $event = $this->createEvent($this->createUser('organizer'));
        $url = "/api/events/{$event->id}/announcements";
        $body = ['title' => 'Test', 'message' => 'Test'];

        Sanctum::actingAs($this->createUser('organizer'));
        $this->postJson($url, $body)->assertForbidden();

        Sanctum::actingAs($this->createUser('participant'));
        $this->postJson($url, $body)->assertForbidden();

        $this->assertDatabaseCount('announcements', 0);
    }

    public function test_validation_et_evenement_introuvable(): void
    {
        $organizer = $this->createUser('organizer');
        $event = $this->createEvent($organizer);
        Sanctum::actingAs($organizer);

        $this->postJson("/api/events/{$event->id}/announcements", [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'message']);
        $this->getJson('/api/events/999/announcements')->assertNotFound();
    }
}
