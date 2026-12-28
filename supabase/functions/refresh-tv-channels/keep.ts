import type { Verified } from "./check.ts";

/**
 * How long a channel stays on the list after it was last seen playing.
 *
 * The check is one attempt at one moment, and the hosts these streams live
 * on come and go by the minute: a link that answers nothing at three in the
 * morning is often back before breakfast. Dropping a channel on that single
 * attempt took `VTV2`, `VTV3` and `VTV4` off the air for two days at a time.
 * A week is three more runs, which is enough to tell a bad night from a
 * station that has gone.
 */
const GRACE_MS = 7 * 24 * 60 * 60 * 1000;

export interface Listed extends Verified {
  /** When the channel was last seen playing, as an ISO timestamp. */
  checkedAt: string;
}

/**
 * The channels that go on the list: the ones playing now, and the ones that
 * were not but were a few days ago.
 *
 * [lastSeen] is when each channel on the current list, by slug, was last
 * seen playing. A channel kept on the strength of it keeps that date too, so
 * that it runs out rather than being renewed by every run that fails to
 * find it.
 */
export function keepRecent(
  verified: Verified[],
  lastSeen: Map<string, string>,
  now: Date,
): Listed[] {
  const listed: Listed[] = [];
  for (const entry of verified) {
    if (entry.urls.length > 0) {
      listed.push({ ...entry, checkedAt: now.toISOString() });
      continue;
    }

    const seen = lastSeen.get(entry.channel.slug);
    if (seen === undefined || entry.failed.length === 0) continue;
    if (now.getTime() - new Date(seen).getTime() > GRACE_MS) continue;
    listed.push({ ...entry, urls: entry.failed, checkedAt: seen });
  }
  return listed;
}
