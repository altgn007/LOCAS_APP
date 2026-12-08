// Signs in as the demo user and saves the API responses the screenshots show.
// Usage: node fetch-data.mjs <path-to-backend-.env> <out.json>
import { readFileSync, writeFileSync } from 'node:fs';

const [envPath, outPath] = process.argv.slice(2);
const env = Object.fromEntries(
  readFileSync(envPath, 'utf8')
    .split(/\r?\n/)
    .filter((l) => l && !l.startsWith('#') && l.includes('='))
    .map((l) => [l.slice(0, l.indexOf('=')), l.slice(l.indexOf('=') + 1).replace(/^"|"$/g, '')]),
);
const base = `http://localhost:${env.PORT || 3000}`;

const call = async (path, token, init = {}) => {
  const res = await fetch(base + path, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
  });
  if (!res.ok) throw new Error(`${path}: ${res.status}`);
  return res.status === 204 ? null : res.json();
};

const { accessToken: t, user } = await call('/auth/login', null, {
  method: 'POST',
  body: JSON.stringify({ emailOrUsername: 'demo', password: env.DEMO_PASSWORD }),
});

const here = { lat: 41.0256, lng: 28.9744 }; // next to Galata Tower
const venues = await call(`/venues?lat=${here.lat}&lng=${here.lng}`, t);
const galata = venues.find((v) => v.name.startsWith('Galata'));
const moda = venues.find((v) => v.name.startsWith('Moda'));
const data = {
  user,
  here,
  venues,
  venue: await call(`/venues/${moda.id}`, t),
  venuePosts: await call(`/posts?venueId=${moda.id}`, t),
  feed: await call('/posts/feed', t),
  friendsNow: await call('/checkins/friends', t),
  stats: await call(`/users/${user.id}/stats`, t),
  current: await call('/checkins/current', t),
  friends: await call('/friends', t),
  requests: await call('/friends/requests', t),
  notifications: await call('/notifications', t),
  people: await call('/users?q=e', t),
};
writeFileSync(outPath, JSON.stringify(data, null, 2));
console.log(
  `venues=${venues.length} feed=${data.feed.length} friendsNow=${data.friendsNow.length} ` +
    `notifications=${data.notifications.length} friends=${data.friends.length} ` +
    `incoming=${data.requests.incoming.length} galata=${galata.activeCheckIns}/${galata.capacity} ${galata.crowdLevel}`,
);
