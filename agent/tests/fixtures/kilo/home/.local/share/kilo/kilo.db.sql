-- Kilo CLI / current extension (OpenCode fork). Build kilo.db from this file at test time.
-- Column lists beyond 8-formats.md are guesses; parsers must read only message.data, session_message.data, the first user text part and session.directory.
CREATE TABLE session (id TEXT PRIMARY KEY, directory TEXT NOT NULL, title TEXT,
 tokens_input INTEGER, tokens_output INTEGER, tokens_reasoning INTEGER, tokens_cache_read INTEGER, tokens_cache_write INTEGER, cost REAL,
 time_created INTEGER NOT NULL, time_updated INTEGER NOT NULL);
CREATE TABLE message (id TEXT PRIMARY KEY, session_id TEXT NOT NULL, time_created INTEGER NOT NULL, time_updated INTEGER NOT NULL, data TEXT NOT NULL);
CREATE TABLE part (id TEXT PRIMARY KEY, message_id TEXT NOT NULL, session_id TEXT NOT NULL, time_created INTEGER NOT NULL, data TEXT NOT NULL);
CREATE TABLE session_message (id TEXT PRIMARY KEY, session_id TEXT NOT NULL, type TEXT NOT NULL, seq INTEGER, time_created INTEGER NOT NULL, time_updated INTEGER NOT NULL, data TEXT NOT NULL);

INSERT INTO session VALUES ('ses_k0001', '/home/alex/demo-app', 'CANARY-AITITLE-kilo', 4700, 400, 0, 2500, 0, 0.01, 1765300000000, 1765300200000);
-- Imported from the legacy extension: "legacy" model and zero tokens.
INSERT INTO session VALUES ('ses_k0002', '/home/alex/old-project', 'Imported legacy task', 0, 0, 0, 0, 0, 0, 1760000000000, 1760000000000);

INSERT INTO message VALUES ('msg_k0000', 'ses_k0001', 1765300000000, 1765300000000,
 '{"id":"msg_k0000","sessionID":"ses_k0001","role":"user","time":{"created":1765300000000}}');
INSERT INTO message VALUES ('msg_k0001', 'ses_k0001', 1765300010000, 1765300016000,
 '{"id":"msg_k0001","sessionID":"ses_k0001","role":"assistant","time":{"created":1765300010000,"completed":1765300016000},"modelID":"x-ai/grok-code-example","providerID":"openrouter","path":{"cwd":"/home/alex/demo-app","root":"/home/alex/demo-app"},"cost":0.004,"tokens":{"input":2500,"output":180,"reasoning":0,"cache":{"read":0,"write":0}},"finish":"stop"}');
INSERT INTO message VALUES ('msg_k0002', 'ses_k0002', 1760000000000, 1760000000000,
 '{"id":"msg_k0002","sessionID":"ses_k0002","role":"assistant","time":{"created":1760000000000},"modelID":"legacy","providerID":"legacy","path":{"cwd":"/home/alex/old-project","root":"/home/alex/old-project"},"cost":0,"tokens":{"input":0,"output":0,"reasoning":0,"cache":{"read":0,"write":0}}}');

INSERT INTO session_message VALUES ('msg_k0003', 'ses_k0001', 'assistant', 3, 1765300100000, 1765300108000,
 '{"model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.006,"tokens":{"input":2200,"output":220,"reasoning":0,"cache":{"read":2500,"write":0}},"time":{"created":1765300100000,"completed":1765300108000},"finish":"stop","content":[]}');

INSERT INTO part VALUES ('prt_k0000', 'msg_k0000', 'ses_k0001', 1765300000000,
 '{"type":"text","text":"Write unit tests for the date helper, covering leap years and time zones. CANARY-PROMPT-kilo-0001"}');
INSERT INTO part VALUES ('prt_k0001', 'msg_k0001', 'ses_k0001', 1765300016000,
 '{"type":"text","text":"CANARY-OUTPUT-kilo-0001"}');
