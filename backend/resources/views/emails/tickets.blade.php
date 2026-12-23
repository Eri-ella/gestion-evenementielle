<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="utf-8">
    <title>Vos billets</title>
</head>
<body style="font-family: Arial, sans-serif; color: #101828; max-width: 520px; margin: 0 auto;">
    <h1 style="color: #1E2A5E;">Vos billets sont prêts 🎟️</h1>

    <p>Bonjour {{ $reservation->user->name }},</p>

    <p>
        Merci pour votre réservation pour <strong>{{ $reservation->event->title }}</strong>
        ({{ $reservation->event->city }}).
    </p>

    <p>
        {{ $reservation->quantity }} billet(s)
        @if ($reservation->ticketType) « {{ $reservation->ticketType->name }} » @endif
        — total : {{ number_format((float) $reservation->total_price, 0, ',', ' ') }} FCFA
    </p>

    <p>Présentez l'un de ces codes à l'entrée :</p>

    @foreach ($reservation->tickets as $ticket)
        <div style="border: 2px dashed #F26A4F; border-radius: 12px; padding: 12px; margin-bottom: 8px; text-align: center;">
            <div style="font-size: 12px; color: #667085;">Billet {{ $loop->iteration }}</div>
            <div style="font-size: 22px; font-weight: bold; letter-spacing: 3px;">{{ $ticket->code }}</div>
        </div>
    @endforeach

    <p style="color: #667085; font-size: 12px;">Ne partagez pas ces codes : chacun n'est valable qu'une fois.</p>
</body>
</html>
