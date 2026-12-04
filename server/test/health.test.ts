import { SELF } from "cloudflare:test";
import { expect, it } from "vitest";
import pkg from "../package.json";

it("GET /api/health returns ok + version", async () => {
  const res = await SELF.fetch("https://example.com/api/health");
  expect(res.status).toBe(200);
  expect(await res.json()).toEqual({ ok: true, version: pkg.version });
});
