'use client';

import Link from 'next/link';
import { useParams } from 'next/navigation';
import { useEffect, useState } from 'react';
import { ChordSheet } from '@/components/ChordSheet';
import PdfReader from '@/components/PdfReader';
import { transposeKey } from '@/lib/chordpro';
import { useStore } from '@/lib/store';

function usePersisted<T>(key: string, initial: T): [T, (v: T) => void] {
  const [value, setValue] = useState<T>(initial);
  useEffect(() => {
    try {
      const raw = localStorage.getItem(key);
      if (raw !== null) setValue(JSON.parse(raw) as T);
    } catch {
      /* ignore */
    }
  }, [key]);
  const set = (v: T) => {
    setValue(v);
    try {
      localStorage.setItem(key, JSON.stringify(v));
    } catch {
      /* ignore */
    }
  };
  return [value, set];
}

const isImage = (url: string) => /\.(png|jpe?g|gif|webp|svg)(\?|$)/i.test(url);

const bundledScores: Record<string, string> = {
  '00000000-0000-0000-0003-000000000001': '/scores/hark-the-herald-angels-sing.pdf',
  '00000000-0000-0000-0003-000000000003': '/scores/angels-we-have-heard-on-high.pdf',
  '00000000-0000-0000-0003-000000000005': '/scores/praise.pdf',
  '00000000-0000-0000-0003-000000000006': '/scores/the-first-noel.pdf',
  '00000000-0000-0000-0003-000000000007': '/scores/silent-night.pdf',
  '00000000-0000-0000-0003-000000000010': '/scores/what-a-beautiful-name.pdf',
};
const firstNoelId = '00000000-0000-0000-0003-000000000006';
const praiseId = '00000000-0000-0000-0003-000000000005';
const joyToTheWorldId = '00000000-0000-0000-0003-000000000011';

export default function SongPage() {
  const { id } = useParams<{ id: string }>();
  const { songs, eventState, loading } = useStore();
  const song = songs.find((s) => s.id === id);

  const [showChords, setShowChords] = usePersisted('tc.showChords', true);
  const [fontSize, setFontSize] = usePersisted('tc.fontSize', 20);
  const [transpose, setTranspose] = useState(0);
  const [selectedTab, setSelectedTab] = useState<{ id: string; tab: 'lyrics' | 'score' }>();

  if (!song) {
    return (
      <div className="space-y-3">
        <p className="text-ink-500">{loading ? 'Loading…' : 'Song not found.'}</p>
        <Link href="/songs" className="btn-secondary">
          ← All songs
        </Link>
      </div>
    );
  }

  const isLive = eventState.current_song_id === song.id;
  const scoreUrl = song.score_url || bundledScores[id] || null;
  const scoreIsImage = scoreUrl !== null && isImage(scoreUrl);
  const defaultTab = scoreUrl && !scoreIsImage && id in bundledScores ? 'score' : 'lyrics';
  const tab = selectedTab?.id === id ? selectedTab.tab : defaultTab;
  const showingScore = scoreUrl && tab === 'score';

  return (
    <div className="space-y-4">
      <div>
        <Link href="/songs" className="text-sm text-gold-600 dark:text-gold-400">
          ← All songs
        </Link>
        <h2 className="mt-1 text-4xl leading-tight">{song.title}</h2>
        {song.author && <p className="serif-italic text-lg text-ink-500 dark:text-ink-300">{song.author}</p>}
        {isLive && (
          <p className="mt-1 inline-block rounded-full bg-gold-500 px-3 py-0.5 text-sm font-semibold text-ink-950">
            Singing now{eventState.current_section ? ` · ${eventState.current_section}` : ''}
          </p>
        )}
      </div>

      <div className="flex flex-wrap items-center gap-2 rounded-lg border border-ink-200 bg-ink-50 p-2 text-sm dark:border-ink-800 dark:bg-ink-900">
        {scoreUrl && (
          <div className="inline-flex overflow-hidden rounded-lg border border-ink-300 dark:border-ink-700">
            {(['lyrics', 'score'] as const).map((t) => (
              <button
                key={t}
                onClick={() => setSelectedTab({ id, tab: t })}
                className={`px-3 py-1 font-semibold ${tab === t ? 'bg-tram-700 text-ink-100 dark:bg-gold-500 dark:text-ink-950' : ''}`}
              >
                {t === 'lyrics' ? 'Lyrics' : 'Score'}
              </button>
            ))}
          </div>
        )}
        {!scoreUrl && id === joyToTheWorldId && (
          <a
            href="https://michaelkravchuk.com/free-choir-sheet-music-joy-to-the-world/"
            target="_blank"
            rel="noreferrer"
            className="btn-secondary px-3 py-1 text-sm"
          >
            Score (D major)
          </a>
        )}
        {!showingScore && (
          <>
            <button className="btn-secondary px-3 py-1 text-sm" onClick={() => setShowChords(!showChords)}>
              {showChords ? 'Hide chords' : 'Show chords'}
            </button>
            {showChords && (
              <span className="inline-flex items-center gap-1">
                <button className="btn-secondary px-2.5 py-1 text-sm" onClick={() => setTranspose(transpose - 1)} aria-label="Transpose down">
                  −
                </button>
                <span className="min-w-[4.5rem] text-center font-semibold">
                  {song.song_key ? `Key ${transposeKey(song.song_key, transpose)}` : `${transpose > 0 ? '+' : ''}${transpose}`}
                </span>
                <button className="btn-secondary px-2.5 py-1 text-sm" onClick={() => setTranspose(transpose + 1)} aria-label="Transpose up">
                  +
                </button>
              </span>
            )}
            <span className="ml-auto inline-flex items-center gap-1">
              <button className="btn-secondary px-2.5 py-1 text-sm" onClick={() => setFontSize(Math.max(14, fontSize - 2))} aria-label="Smaller text">
                A−
              </button>
              <button className="btn-secondary px-2.5 py-1 text-sm" onClick={() => setFontSize(Math.min(40, fontSize + 2))} aria-label="Larger text">
                A+
              </button>
            </span>
          </>
        )}
      </div>

      {showingScore && id === firstNoelId && (
        <p className="card text-sm">
          Sing verses 1, 2, 3, and 5, with the refrain after each verse. Skip verse 4.
        </p>
      )}
      {showingScore && id === praiseId && scoreUrl === bundledScores[praiseId] && (
        <p className="card text-sm">
          The score is in D major; the lyrics and chords are in A major by default.
        </p>
      )}

      {showingScore ? (
        scoreIsImage ? (
          <div className="card">
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img src={scoreUrl} alt={`Score for ${song.title}`} className="w-full rounded-lg bg-white" />
          </div>
        ) : (
          <PdfReader key={scoreUrl} src={scoreUrl} label="score" />
        )
      ) : (
        <ChordSheet
          chordpro={song.chordpro}
          transpose={transpose}
          showChords={showChords}
          fontSize={fontSize}
          activeSection={isLive ? eventState.current_section : null}
        />
      )}
    </div>
  );
}
