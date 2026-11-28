import http from 'k6/http';
import { check } from 'k6';

export const options = {
  vus: 20,
  duration: '15s',
};

const BASE_URL = __ENV.TARGET_URL || 'http://localhost:18080';

export default function () {
  const healthRes = http.get(`${BASE_URL}/health`);
  check(healthRes, { 'health 200': (r) => r.status === 200 });

  const itemsRes = http.get(`${BASE_URL}/api/items`);
  check(itemsRes, { 'items 200': (r) => r.status === 200 });

  const computeRes = http.post(
    `${BASE_URL}/api/compute`,
    JSON.stringify({ input: 'rust-magic-demo', rounds: 500 }),
    { headers: { 'Content-Type': 'application/json' } }
  );
  check(computeRes, { 'compute 200': (r) => r.status === 200 });
}
