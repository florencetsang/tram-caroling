'use client';

import Link from 'next/link';
import { useState } from 'react';
import { Avatar, MyPrayerPartners } from '@/components/ProfileBits';
import { useStore } from '@/lib/store';

export default function PeoplePage() {
  const { profiles, user, mode, isSongLeader } = useStore();
  const [query, setQuery] = useState('');

  if (isSongLeader) {
    return (
      <div className="card space-y-3 text-center">
        <h2 className="text-3xl">Participants</h2>
        <p className="text-ink-600 dark:text-ink-400">Song leaders don’t have access to the participant list.</p>
        <Link href="/me" className="btn-primary">Go to Me</Link>
      </div>
    );
  }

  if (mode === 'supabase' && !user) {
    return (
      <div className="card space-y-3 text-center">
        <p className="text-4xl">👥</p>
        <h2 className="text-3xl">Participants</h2>
        <p className="text-ink-600 dark:text-ink-400">Sign in to see who else is on the tram and connect with them.</p>
        <Link href="/me" className="btn-primary">
          Sign in
        </Link>
      </div>
    );
  }

  const q = query.trim().toLowerCase();
  const list = q
    ? profiles.filter((p) => [p.display_name, p.church, p.bio, p.mbti].some((v) => v?.toLowerCase().includes(q)))
    : profiles;

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <h2 className="text-3xl">Participants</h2>
        <span className="text-sm text-ink-500">{profiles.length} people</span>
      </div>
      <MyPrayerPartners />
      <input
        className="input"
        type="search"
        placeholder="Search by name or church"
        value={query}
        onChange={(e) => setQuery(e.target.value)}
      />
      <ul className="space-y-2">
        {list.map((p) => (
          <li key={p.id}>
            <Link href={`/people/${p.id}`} className="card flex items-center gap-3">
              <Avatar profile={p} />
              <span className="min-w-0 flex-1">
                <span className="block truncate text-lg font-semibold">
                  {p.display_name}
                  {p.id === user?.profile_id && <span className="ml-2 text-sm font-normal text-ink-500">(you)</span>}
                </span>
                {(p.church || p.bio) && (
                  <span className="block truncate text-sm text-ink-500">{p.church || p.bio}</span>
                )}
              </span>
              <span aria-hidden className="text-ink-400">
                ›
              </span>
            </Link>
          </li>
        ))}
      </ul>
      {!list.length && <p className="text-ink-500">No one found.</p>}
    </div>
  );
}
