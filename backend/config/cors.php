<?php

declare(strict_types=1);

return [

    'paths' => ['api/*', 'sanctum/csrf-cookie', 'broadcasting/auth'],

    'allowed_methods' => ['*'],

    'allowed_origins' => array_values(array_filter(array_map('trim', explode(',', (string) env(
        'CORS_ALLOWED_ORIGINS',
        'http://localhost:5173,http://127.0.0.1:5173,http://localhost:3000'
    ))))),

    'allowed_origins_patterns' => [
        '#^https?://([\\w-]+\\.)?(e2b\\.app|ngrok\\.io|ngrok-free\\.app|trycloudflare\\.com|localhost|127\\.0\\.0\\.1)(:\\d+)?$#',
    ],

    'allowed_headers' => ['*'],

    'exposed_headers' => ['X-RateLimit-Limit', 'X-RateLimit-Remaining', 'X-Request-Id'],

    'max_age' => 86400,

    'supports_credentials' => true,
];
