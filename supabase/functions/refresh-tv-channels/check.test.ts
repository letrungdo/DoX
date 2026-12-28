import { assertEquals } from "jsr:@std/assert@1";
import { check } from "./check.ts";
import type { Channel } from "./playlist.ts";

const LIVE = `#EXTM3U
#EXT-X-TARGETDURATION:6
#EXT-X-MEDIA-SEQUENCE:81234
#EXTINF:6,
segment.ts
`;

/** A recording: every segment is there, and the list says it is over. */
const RECORDED = `#EXTM3U
#EXT-X-PLAYLIST-TYPE:VOD
#EXT-X-TARGETDURATION:6
#EXTINF:6,
segment.ts
#EXT-X-ENDLIST
`;

const MASTER = `#EXTM3U
#EXT-X-STREAM-INF:BANDWIDTH=800000
recorded.m3u8
`;

const BODIES: Record<string, string> = {
  "/live.m3u8": LIVE,
  "/recorded.m3u8": RECORDED,
  "/master.m3u8": MASTER,
  "/segment.ts": "video",
};

/** Runs [check] on one channel with the network answered from [BODIES]. */
async function resultOf(...paths: string[]) {
  const original = globalThis.fetch;
  globalThis.fetch = (input) => {
    const body = BODIES[new URL(String(input)).pathname];
    return Promise.resolve(
      new Response(body ?? "", { status: body === undefined ? 404 : 200 }),
    );
  };
  try {
    const channel: Channel = {
      slug: "channel",
      name: "Channel",
      sources: paths.map((path) => `https://example.com${path}`),
      logo: null,
      categories: [],
      quality: null,
      isGeoBlocked: false,
      isIntermittent: false,
      headers: {},
    };
    const [verified] = await check([channel], Date.now() + 60_000);
    const pathOf = (url: string) => new URL(url).pathname;
    return {
      urls: verified.urls.map(pathOf),
      failed: verified.failed.map(pathOf),
    };
  } finally {
    globalThis.fetch = original;
  }
}

const urlsOf = async (...paths: string[]) => (await resultOf(...paths)).urls;

Deno.test("a live stream is playing", async () => {
  assertEquals(await urlsOf("/live.m3u8"), ["/live.m3u8"]);
});

Deno.test("a recording is not a channel, though its video is all there", async () => {
  assertEquals(await urlsOf("/recorded.m3u8"), []);
});

Deno.test("a recording behind a master playlist is still a recording", async () => {
  assertEquals(await urlsOf("/master.m3u8"), []);
});

Deno.test("a channel moves past a recording to its live link", async () => {
  assertEquals(await urlsOf("/recorded.m3u8", "/live.m3u8"), ["/live.m3u8"]);
});

Deno.test("a link that did not answer is set apart from a recording", async () => {
  assertEquals(await resultOf("/gone.m3u8", "/recorded.m3u8"), {
    urls: [],
    failed: ["/gone.m3u8"],
  });
});
