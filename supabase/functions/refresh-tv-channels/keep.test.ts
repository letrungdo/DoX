import { assertEquals } from "jsr:@std/assert@1";
import type { Verified } from "./check.ts";
import { keepRecent } from "./keep.ts";

const NOW = new Date("2026-12-30T20:00:00Z");
const daysAgo = (days: number) =>
  new Date(NOW.getTime() - days * 24 * 60 * 60 * 1000).toISOString();

function verified(slug: string, result: Partial<Verified>): Verified {
  return {
    channel: {
      slug,
      name: slug,
      sources: [],
      logo: null,
      categories: [],
      quality: null,
      isGeoBlocked: false,
      isIntermittent: false,
      headers: {},
    },
    urls: [],
    failed: [],
    checked: true,
    ...result,
  };
}

Deno.test("a playing channel is stamped with this run", () => {
  const [kept] = keepRecent(
    [verified("vtv1", { urls: ["a"], failed: ["b"] })],
    new Map([["vtv1", daysAgo(2)]]),
    NOW,
  );
  assertEquals(kept.urls, ["a"]);
  assertEquals(kept.checkedAt, NOW.toISOString());
});

Deno.test("a channel seen playing days ago outlives one failed run", () => {
  const [kept] = keepRecent(
    [verified("vtv2", { failed: ["a", "b"] })],
    new Map([["vtv2", daysAgo(2)]]),
    NOW,
  );
  assertEquals(kept.urls, ["a", "b"]);
  // Not this run's date, or a dead channel would renew itself forever.
  assertEquals(kept.checkedAt, daysAgo(2));
});

Deno.test("a channel silent for longer than the grace period goes", () => {
  const seen = new Map([["vtv2", daysAgo(8)]]);
  assertEquals(
    keepRecent([verified("vtv2", { failed: ["a"] })], seen, NOW),
    [],
  );
});

Deno.test("a channel never seen playing is not let in by failing", () => {
  assertEquals(
    keepRecent([verified("vtv2", { failed: ["a"] })], new Map(), NOW),
    [],
  );
});

Deno.test("a channel with nothing but recordings is not kept", () => {
  const seen = new Map([["ptp", daysAgo(2)]]);
  assertEquals(keepRecent([verified("ptp", {})], seen, NOW), []);
});
