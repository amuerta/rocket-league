import http from 'k6/http';
import { check } from 'k6';

export const options = {
    stages: [
        { duration: '10s', target: 200 },
        { duration: '30s', target: 400 },
        { duration: '10s', target: 800 },
        { duration: '30s', target: 1000 },
        { duration: '10s', target: 0 },
    ],
    thresholds: {
        http_req_duration: ['p(95)<500'],
        http_req_failed: ['rate<0.01'],
    },
};

export default function () {
    const destinations = ['orbit', 'mars'];

    const destination = destinations[__VU % 2];

    const response = http.post(
        'http://localhost:8000/shipping',
        JSON.stringify({
            weight: 2,
            destination: destination,
        }),
        { headers: { 'Content-Type': 'application/json' } }
    );

    check(response, {
        'status is 200': (r) => r.status === 200,
    });
}
