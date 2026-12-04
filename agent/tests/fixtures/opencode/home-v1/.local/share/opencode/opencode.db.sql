-- OpenCode SQLite v1 (1.2+). Build opencode.db from this file at test time.
-- Column lists beyond 8-formats.md (session.*, part.*) are guesses; parsers must read only message.data, the first user text part, and session.directory.
CREATE TABLE session (id TEXT PRIMARY KEY, directory TEXT NOT NULL, title TEXT, time_created INTEGER NOT NULL, time_updated INTEGER NOT NULL);
CREATE TABLE message (id TEXT PRIMARY KEY, session_id TEXT NOT NULL, time_created INTEGER NOT NULL, time_updated INTEGER NOT NULL, data TEXT NOT NULL);
CREATE TABLE part (id TEXT PRIMARY KEY, message_id TEXT NOT NULL, session_id TEXT NOT NULL, time_created INTEGER NOT NULL, data TEXT NOT NULL);

INSERT INTO session VALUES ('ses_v1a', '/home/alex/demo-app', 'CANARY-AITITLE-opencode-v1', 1765099990000, 1765100300000);

INSERT INTO message VALUES ('msg_v1a0000', 'ses_v1a', 1765099990000, 1765099990000,
 '{"id":"msg_v1a0000","sessionID":"ses_v1a","role":"user","time":{"created":1765099990000}}');
INSERT INTO message VALUES ('msg_v1a0001', 'ses_v1a', 1765100000000, 1765100009000,
 '{"id":"msg_v1a0001","sessionID":"ses_v1a","role":"assistant","time":{"created":1765100000000,"completed":1765100009000},"modelID":"claude-sonnet-x-example","providerID":"anthropic","path":{"cwd":"/home/alex/demo-app","root":"/home/alex/demo-app"},"cost":0.015,"tokens":{"total":8400,"input":2000,"output":400,"reasoning":0,"cache":{"read":5000,"write":1000}},"finish":"stop"}');
INSERT INTO message VALUES ('msg_v1a0002', 'ses_v1a', 1765100100000, 1765100106000,
 '{"id":"msg_v1a0002","sessionID":"ses_v1a","role":"assistant","time":{"created":1765100100000,"completed":1765100106000},"modelID":"qwen-coder-example:7b","providerID":"ollama","path":{"cwd":"/home/alex/demo-app","root":"/home/alex/demo-app"},"cost":0,"tokens":{"total":760,"input":700,"output":60,"reasoning":0,"cache":{"read":0,"write":0}},"finish":"stop"}');

-- First part is synthetic (skip for the title); the second is the human prompt.
INSERT INTO part VALUES ('prt_v1a0000', 'msg_v1a0000', 'ses_v1a', 1765099990000,
 '{"type":"text","synthetic":true,"text":"CANARY-PROMPT-opencode-v1-synthetic-0001"}');
INSERT INTO part VALUES ('prt_v1a0001', 'msg_v1a0000', 'ses_v1a', 1765099990001,
 '{"type":"text","text":"Refactor the settings page so each section is its own component. CANARY-PROMPT-opencode-v1-0001"}');
INSERT INTO part VALUES ('prt_v1a0002', 'msg_v1a0001', 'ses_v1a', 1765100009000,
 '{"type":"text","text":"CANARY-OUTPUT-opencode-v1-0001"}');
