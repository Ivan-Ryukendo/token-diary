import { SELF } from "cloudflare:test";
import { expect, it } from "vitest";
import pkg from "../package.json";

it("GET /api/health returns ok + version", async () => {
  const res = await SELF.fetch("https://example.com/api/health");
  expect(res.status).toBe(200);
  expect(await res.json()).toEqual({ ok: true, version: pkg.version });
});

it("unknown /api/* path is a Worker 404, not the dashboard page", async () => {
  const res = await SELF.fetch("https://example.com/api/nope");
  expect(res.status).toBe(404);
  expect(res.headers.get("content-type") ?? "").not.toContain("text/html");
});
