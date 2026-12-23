<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        // Types de billets d'un événement (Standard, Premium, VIP...), prix fixé par l'organisateur.
        Schema::create('ticket_types', function (Blueprint $table) {
            $table->id();
            $table->foreignId('event_id')->constrained()->cascadeOnDelete();
            $table->string('name');
            $table->string('description')->nullable();
            $table->decimal('price', 10, 2)->default(0);
            $table->unsignedInteger('quantity_available')->default(0);
            $table->unsignedInteger('position')->default(0);
            $table->timestamps();
        });

        // Agences où l'on peut retirer ses billets.
        Schema::create('agencies', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('city');
            $table->string('address');
            $table->string('phone')->nullable();
            $table->timestamps();
        });

        Schema::table('events', function (Blueprint $table) {
            $table->dateTime('end_date')->nullable();
            $table->string('image_path')->nullable();
        });

        Schema::table('announcements', function (Blueprint $table) {
            $table->string('image_path')->nullable();
        });

        // Une réservation = une commande : type de billet, paiement, remise.
        Schema::table('reservations', function (Blueprint $table) {
            $table->unsignedBigInteger('ticket_type_id')->nullable()->index();
            $table->string('payment_method')->nullable();
            $table->string('payment_status')->default('paid');
            $table->string('payment_reference')->nullable();
            $table->timestamp('paid_at')->nullable();
            $table->string('delivery_method')->default('email');
            $table->unsignedBigInteger('agency_id')->nullable()->index();
            $table->string('pickup_code')->nullable();
        });

        // Un billet par place achetée, avec son code unique.
        Schema::create('tickets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('reservation_id')->constrained()->cascadeOnDelete();
            $table->unsignedBigInteger('ticket_type_id')->nullable();
            $table->string('code')->unique();
            $table->string('status')->default('valid');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('tickets');

        Schema::table('reservations', function (Blueprint $table) {
            $table->dropColumn([
                'ticket_type_id', 'payment_method', 'payment_status', 'payment_reference',
                'paid_at', 'delivery_method', 'agency_id', 'pickup_code',
            ]);
        });

        Schema::table('announcements', function (Blueprint $table) {
            $table->dropColumn('image_path');
        });

        Schema::table('events', function (Blueprint $table) {
            $table->dropColumn(['end_date', 'image_path']);
        });

        Schema::dropIfExists('agencies');
        Schema::dropIfExists('ticket_types');
    }
};
