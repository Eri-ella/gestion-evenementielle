<?php

namespace Tests\Feature;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class EventTest extends TestCase
{
    use RefreshDatabase;

    private function createUser(string $role, bool $verified = true): User
    {
        $user = User::factory()->create(['role' => $role]);
        $user->forceFill(['is_verified' => $verified])->save();

        return $user;
    }

    private function body(array $changes = []): array
    {
        return array_merge([
            'title' => 'Concert Live',
            'description' => 'Test',
            'city' => 'Cotonou',
            'category' => 'Musique',
            'start_date' => now()->addWeek()->toIso8601String(),
            'price' => 5000,
            'tickets_available' => 10,
        ], $changes);
    }

    public function test_le_proprietaire_cree_modifie_et_supprime(): void
    {
        $organizer = $this->createUser('organizer');
        Sanctum::actingAs($organizer);

        $id = $this->postJson('/api/events', $this->body())
            ->assertCreated()
            ->assertJsonPath('data.organizer_id', $organizer->id)
            ->json('data.id');

        $this->putJson("/api/events/{$id}", $this->body(['title' => 'Nouveau titre']))
            ->assertOk()
            ->assertJsonPath('data.title', 'Nouveau titre');

        $this->deleteJson("/api/events/{$id}")->assertOk();
        $this->assertDatabaseCount('events', 0);
    }

    public function test_acces_refuses(): void
    {
        Sanctum::actingAs($this->createUser('organizer'));
        $id = $this->postJson('/api/events', $this->body())->json('data.id');

        Sanctum::actingAs($this->createUser('organizer'));
        $this->putJson("/api/events/{$id}", $this->body())->assertForbidden();
        $this->deleteJson("/api/events/{$id}")->assertForbidden();

        Sanctum::actingAs($this->createUser('participant'));
        $this->postJson('/api/events', $this->body())->assertForbidden();

        Sanctum::actingAs($this->createUser('organizer', false));
        $this->postJson('/api/events', $this->body())->assertForbidden();

        $this->assertDatabaseCount('events', 1);
    }

    public function test_validation_et_evenement_introuvable(): void
    {
        Sanctum::actingAs($this->createUser('organizer'));

        $this->postJson('/api/events', [])
            ->assertStatus(422)
            ->assertJsonValidationErrors(['title', 'start_date', 'price']);
        $this->postJson('/api/events', $this->body(['start_date' => '2020-01-01', 'price' => -1]))
            ->assertStatus(422)
            ->assertJsonValidationErrors(['start_date', 'price']);
        $this->putJson('/api/events/999', $this->body())->assertNotFound();
        $this->deleteJson('/api/events/999')->assertNotFound();
    }
}
