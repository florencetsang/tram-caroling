const EMBLEMS: Record<string, React.ReactNode> = {
  '01': (
    <>
      <path d="M24 7 27.2 20.8 41 24 27.2 27.2 24 41 20.8 27.2 7 24 20.8 20.8Z" />
      <path d="m11 11 4.1 4.1M32.9 32.9 37 37M37 11l-4.1 4.1M15.1 32.9 11 37" />
      <circle cx="24" cy="24" r="1.4" fill="currentColor" stroke="none" />
    </>
  ),
  '02': (
    <>
      <path d="M24 16v16M18 12c-7 6-7 18 0 24M12 7C0 18 0 30 12 41M30 12c7 6 7 18 0 24M36 7c12 11 12 23 0 34" />
      <circle cx="24" cy="8" r="1.2" fill="currentColor" stroke="none" />
      <circle cx="24" cy="40" r="1.2" fill="currentColor" stroke="none" />
    </>
  ),
  '03': (
    <>
      <path d="M24 5v5M14 16h20M17 17l2 20h10l2-20M16 16l8-6 8 6M19 37h10M22 41h4" />
      <path d="M24 21c-4 4-4 8 0 10 4-2 4-6 0-10ZM8 21l3 1M37 22l3-1M9 34l3-2M36 32l3 2" />
    </>
  ),
};

/** Splits e.g. "🎄 01 · Christmas Joy" into its set number and emoji-free label. */
export function parseSession(session: string) {
  const label = session.replace(/^[^\p{L}\p{N}]+/u, '');
  return { num: label.match(/^(\d{2})\b/)?.[1], label };
}

export default function SessionEmblem({ num, className }: { num?: string; className?: string }) {
  const emblem = num && EMBLEMS[num];
  if (!emblem) return null;
  return (
    <svg
      viewBox="0 0 48 48"
      fill="none"
      stroke="currentColor"
      strokeWidth={1.65}
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      className={className}
    >
      {emblem}
    </svg>
  );
}
