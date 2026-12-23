<?php

namespace App\Services\Payments;

class PaymentResult
{
    public function __construct(
        public bool $success,
        public string $reference,
        public ?string $message = null,
    ) {}
}
