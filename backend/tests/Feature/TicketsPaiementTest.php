<?php

namespace Tests\Feature;

use App\Mail\TicketsMail;
use App\Models\Agency;
use App\Models\Event;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Mail;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

// Types de billets, paiement simulé, remise par email ou en agence.
class TicketsPaiementTest extends TestCase
{
    use RefreshDatabase;

    private function organizer(): User
    {
        return User::factory()->create(['role' => 'organizer', 'is_verified' => true]);
    }

    private function eventWithTypes(User $organizer, string $start = '2027-01-10 20:00:00'): Event
    {
        $event = Event::create([
            'organizer_id' => $organizer->id,
            'title' => 'Concert Live',
            'description' => 'Un grand concert.',
            'city' => 'Cotonou',
            'category' => 'Musique',
            'start_date' => $start,
            'price' => 0,
            'tickets_available' => 0,
        ]);

        $event->ticketTypes()->createMany([
            ['name' => 'Standard', 'price' => 5000, 'quantity_available' => 10, 'position' => 0],
            ['name' => 'Premium', 'price' => 15000, 'quantity_available' => 5, 'position' => 1],
            ['name' => 'VIP', 'price' => 30000, 'quantity_available' => 2, 'position' => 2],
        ]);
        $event->syncFromTicketTypes();

        return $event->fresh();
    }

    public function test_le_detail_liste_les_types_de_billets(): void
    {
        $event = $this->eventWithTypes($this->organizer());
        Sanctum::actingAs(User::factory()->create());

        $response = $this->getJson("/api/events/{$event->id}")
            ->assertOk()
            ->assertJsonCount(3, 'data.ticket_types')
            ->assertJsonPath('data.ticket_types.2.name', 'VIP')
            ->assertJsonPath('data.tickets_available', 17)
            ->assertJsonPath('data.is_past', false);

        // « À partir de » : le prix du billet le moins cher.
        $this->assertEquals(5000, $response->json('data.price'));
    }

    public function test_achat_vip_paye_par_mobile_money(): void
    {
        Mail::fake();
        $event = $this->eventWithTypes($this->organizer());
        $vip = $event->ticketTypes()->where('name', 'VIP')->first();
        Sanctum::actingAs(User::factory()->create());

        $response = $this->postJson("/api/events/{$event->id}/reserve", [
            'ticket_type_id' => $vip->id,
            'quantity' => 2,
            'payment_method' => 'momo',
            'phone' => '+22964000001',
            'delivery_method' => 'email',
        ])
            ->assertCreated()
            ->assertJsonPath('data.ticket_type_name', 'VIP')
            ->assertJsonPath('data.payment_status', 'paid')
            ->assertJsonCount(2, 'data.tickets');

        $this->assertEquals(60000, $response->json('data.total_price'));
        $this->assertSame(0, $vip->fresh()->quantity_available);
        $this->assertSame(15, $event->fresh()->tickets_available);
        Mail::assertSent(TicketsMail::class, 1);

        // Le VIP est épuisé.
        $this->postJson("/api/events/{$event->id}/reserve", [
            'ticket_type_id' => $vip->id,
            'quantity' => 1,
            'payment_method' => 'momo',
            'phone' => '+22964000001',
        ])->assertStatus(422)->assertJsonValidationErrors('quantity');
    }

    public function test_paiement_refuse_ne_change_pas_le_stock(): void
    {
        Mail::fake();
        $event = $this->eventWithTypes($this->organizer());
        $standard = $event->ticketTypes()->first();
        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/events/{$event->id}/reserve", [
            'ticket_type_id' => $standard->id,
            'quantity' => 1,
            'payment_method' => 'momo',
            'phone' => '+22961230000',
        ])->assertStatus(422)->assertJsonValidationErrors('payment');

        $this->assertSame(10, $standard->fresh()->quantity_available);
        $this->getJson('/api/my-reservations')->assertJsonCount(0, 'data');
        Mail::assertNothingSent();
    }

    public function test_billet_gratuit_sans_paiement(): void
    {
        Mail::fake();
        $organizer = $this->organizer();
        $event = Event::create([
            'organizer_id' => $organizer->id,
            'title' => 'Tous à Ouidah',
            'description' => 'Accès libre.',
            'city' => 'Ouidah',
            'category' => 'Business',
            'start_date' => '2027-01-02 08:00:00',
            'price' => 0,
            'tickets_available' => 0,
        ]);
        $event->ticketTypes()->create(['name' => 'Accès libre', 'price' => 0, 'quantity_available' => 50, 'position' => 0]);
        $event->syncFromTicketTypes();

        Sanctum::actingAs(User::factory()->create());

        $this->postJson("/api/events/{$event->id}/reserve", ['quantity' => 2])
            ->assertCreated()
            ->assertJsonPath('data.payment_method', 'free')
            ->assertJsonCount(2, 'data.tickets');
    }

    public function test_retrait_en_agence(): void
    {
        Mail::fake();
        $event = $this->eventWithTypes($this->organizer());
        $agency = Agency::create(['name' => 'Agence Test', 'city' => 'Cotonou', 'address' => 'Rue 1']);
        Sanctum::actingAs(User::factory()->create());

        // L'agence est obligatoire pour un retrait.
        $this->postJson("/api/events/{$event->id}/reserve", [
            'quantity' => 1,
            'payment_method' => 'card',
            'delivery_method' => 'agency',
        ])->assertStatus(422)->assertJsonValidationErrors('agency_id');

        $response = $this->postJson("/api/events/{$event->id}/reserve", [
            'quantity' => 1,
            'payment_method' => 'card',
            'delivery_method' => 'agency',
            'agency_id' => $agency->id,
        ])->assertCreated()->assertJsonPath('data.agency.name', 'Agence Test');

        $this->assertStringStartsWith('RET-', $response->json('data.pickup_code'));
        Mail::assertNothingSent();

        $this->getJson('/api/agencies')->assertOk()->assertJsonCount(1, 'data');
    }

    public function test_evenement_termine_non_reservable(): void
    {
        $event = $this->eventWithTypes($this->organizer(), '2020-01-01 10:00:00');
        Sanctum::actingAs(User::factory()->create());

        $this->getJson("/api/events/{$event->id}")->assertJsonPath('data.is_past', true);
        $this->postJson("/api/events/{$event->id}/reserve", ['quantity' => 1])
            ->assertStatus(422)
            ->assertJsonValidationErrors('event');
    }

    public function test_l_organisateur_gere_ses_types_de_billets(): void
    {
        $organizer = $this->organizer();
        $event = $this->eventWithTypes($organizer);
        $participant = User::factory()->create();

        Sanctum::actingAs($organizer);
        $id = $this->postJson("/api/events/{$event->id}/ticket-types", [
            'name' => 'Early Bird',
            'price' => 3000,
            'quantity_available' => 20,
        ])->assertCreated()->json('data.id');

        $this->assertSame(37, $event->fresh()->tickets_available);
        $this->assertEquals(3000, $event->fresh()->price);

        $this->putJson("/api/ticket-types/{$id}", [
            'name' => 'Early Bird',
            'price' => 3500,
            'quantity_available' => 10,
        ])->assertOk()->assertJsonPath('data.name', 'Early Bird');

        // Un autre organisateur n'a pas la main.
        Sanctum::actingAs($this->organizer());
        $this->deleteJson("/api/ticket-types/{$id}")->assertForbidden();

        // Un billet vendu : on ne peut plus supprimer le type.
        Sanctum::actingAs($participant);
        Mail::fake();
        $this->postJson("/api/events/{$event->id}/reserve", [
            'ticket_type_id' => $id,
            'quantity' => 1,
            'payment_method' => 'momo',
            'phone' => '+22964000001',
        ])->assertCreated();

        Sanctum::actingAs($organizer);
        $this->deleteJson("/api/ticket-types/{$id}")->assertStatus(422);
    }

    public function test_creation_d_un_evenement_avec_types_de_billets(): void
    {
        Sanctum::actingAs($this->organizer());

        $response = $this->postJson('/api/events', [
            'title' => 'Soirée Afro',
            'description' => 'Une soirée.',
            'city' => 'Cotonou',
            'category' => 'Musique',
            'start_date' => '2027-03-01T20:00:00Z',
            'end_date' => '2027-03-02T02:00:00Z',
            'ticket_types' => [
                ['name' => 'Standard', 'price' => 2000, 'quantity_available' => 100],
                ['name' => 'VIP', 'price' => 10000, 'quantity_available' => 20],
            ],
        ])
            ->assertCreated()
            ->assertJsonCount(2, 'data.ticket_types')
            ->assertJsonPath('data.tickets_available', 120)
            ->assertJsonPath('data.end_date', '2027-03-02T02:00:00Z');

        $this->assertEquals(2000, $response->json('data.price'));
    }
}
