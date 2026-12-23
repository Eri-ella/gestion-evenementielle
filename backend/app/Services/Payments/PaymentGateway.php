<?php

namespace App\Services\Payments;

// Contrat commun à tous les moyens de paiement : le jour où l'on branche FedaPay ou un autre
// agrégateur, on écrit une nouvelle classe qui implémente cette interface.
interface PaymentGateway
{
    // $method : 'momo' (mobile money) ou 'card'.
    public function charge(string $method, float $amount, ?string $phone): PaymentResult;
}
