<?php

namespace App\Services\Payments;

use Illuminate\Support\Str;

// Paiement simulé : aucun argent ne circule. Pour tester un échec, utiliser un numéro
// de mobile money qui se termine par 0000.
class SimulatedPaymentGateway implements PaymentGateway
{
    public function charge(string $method, float $amount, ?string $phone): PaymentResult
    {
        $reference = 'SIM-'.strtoupper(Str::random(10));

        if ($method === 'momo' && $phone !== null) {
            $digits = preg_replace('/\D/', '', $phone);

            if (str_ends_with($digits, '0000')) {
                return new PaymentResult(false, $reference, 'Paiement refusé (numéro de test).');
            }
        }

        return new PaymentResult(true, $reference);
    }
}
