-- OpenCode SQLite v2 (2.x). Build opencode.db from this file at test time.
-- session_v2 columns beyond directory, title, fork_session_id, fork_boundary (JSON text), tokens_*, cost are guesses.
CREATE TABLE session_v2 (id TEXT PRIMARY KEY, directory TEXT NOT NULL, title TEXT, fork_session_id TEXT, fork_boundary TEXT,
 tokens_input INTEGER, tokens_output INTEGER, tokens_reasoning INTEGER, tokens_cache_read INTEGER, tokens_cache_write INTEGER, cost REAL,
 time_created INTEGER NOT NULL, time_updated INTEGER NOT NULL);
CREATE TABLE session_message (id TEXT PRIMARY KEY, session_id TEXT NOT NULL, type TEXT NOT NULL, seq INTEGER, time_created INTEGER NOT NULL, time_updated INTEGER NOT NULL, data TEXT NOT NULL);
CREATE TABLE session_part (message_id TEXT NOT NULL, session_id TEXT NOT NULL, ordinal INTEGER NOT NULL, type TEXT NOT NULL, call_id TEXT, data TEXT NOT NULL,
 PRIMARY KEY (message_id, ordinal));

-- Windows project, stored with forward slashes. Parent seqs are sparse: 1, 2, 5, 8, 9, 10, 11.
INSERT INTO session_v2 VALUES ('ses_v2a', 'C:/Users/alex/proj/demo', 'CANARY-AITITLE-opencode-v2', NULL, NULL, 7800, 740, 50, 6000, 0, 0.014, 1765200000000, 1765200700000);
-- Fork "through" msg_v2a0002 (parent seq 2): skip fork rows with seq <= 2. Counters are fork-local.
INSERT INTO session_v2 VALUES ('ses_v2b', 'C:/Users/alex/proj/demo', 'Fork B', 'ses_v2a', '{"type":"through","messageID":"msg_v2a0002"}', 800, 120, 0, 0, 0, 0.0038, 1765200500000, 1765200600000);
-- Fork "before" msg_v2a0008 (parent seq 8): cutoff = greatest parent seq below 8 = 5, so skip seq <= 5 and keep seq 6.
INSERT INTO session_v2 VALUES ('ses_v2c', 'C:/Users/alex/proj/demo', 'Fork C', 'ses_v2a', '{"type":"before","messageID":"msg_v2a0008"}', 600, 70, 0, 0, 0, 0.0027, 1765200800000, 1765200900000);

INSERT INTO session_message VALUES ('msg_v2a0001', 'ses_v2a', 'user', 1, 1765200000000, 1765200000000,
 '{"text":"Add a dark mode toggle to the header and remember the choice per user. CANARY-PROMPT-opencode-v2-0001","content":[]}');
INSERT INTO session_message VALUES ('msg_v2a0002', 'ses_v2a', 'assistant', 2, 1765200010000, 1765200018000,
 '{"model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.009,"tokens":{"input":1500,"output":300,"reasoning":50,"cache":{"read":4000,"write":0}},"time":{"created":1765200010000,"firstToken":1765200011000,"completed":1765200018000},"finish":"stop","content":[]}');
INSERT INTO session_message VALUES ('msg_v2a0005', 'ses_v2a', 'assistant', 5, 1765200100000, 1765200110000,
 '{"model":{"id":"qwen-coder-example-14b","providerID":"lmstudio"},"cost":0,"tokens":{"input":3000,"output":120,"reasoning":0,"cache":{"read":0,"write":0}},"time":{"created":1765200100000,"completed":1765200110000},"finish":"stop","content":[]}');
INSERT INTO session_message VALUES ('msg_v2a0008', 'ses_v2a', 'compaction', 8, 1765200200000, 1765200210000,
 '{"status":"completed","summary":"CANARY-OUTPUT-opencode-v2-compact-0001","model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.001,"tokens":{"input":3000,"output":200,"reasoning":0,"cache":{"read":0,"write":0}},"time":{"created":1765200200000,"completed":1765200210000},"content":[]}');
INSERT INTO session_message VALUES ('msg_v2a0009', 'ses_v2a', 'compaction', 9, 1765200300000, 1765200300000,
 '{"status":"running","model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"time":{"created":1765200300000},"content":[]}');
INSERT INTO session_message VALUES ('msg_v2a0010', 'ses_v2a', 'compaction', 10, 1765200400000, 1765200405000,
 '{"status":"failed","model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.0005,"tokens":{"input":2500,"output":10,"reasoning":0,"cache":{"read":0,"write":0}},"time":{"created":1765200400000,"completed":1765200405000},"content":[]}');
INSERT INTO session_message VALUES ('msg_v2a0011', 'ses_v2a', 'assistant', 11, 1765200600000, 1765200605000,
 '{"model":{"id":"claude-sonnet-x-example","providerID":"claude-agent"},"cost":0.004,"tokens":{"input":300,"output":120,"reasoning":0,"cache":{"read":2000,"write":0}},"time":{"created":1765200600000,"completed":1765200605000},"finish":"stop","content":[]}');

INSERT INTO session_message VALUES ('msg_v2b0001', 'ses_v2b', 'user', 1, 1765200000000, 1765200000000,
 '{"text":"Add a dark mode toggle to the header and remember the choice per user. CANARY-PROMPT-opencode-v2-0001","content":[]}');
INSERT INTO session_message VALUES ('msg_v2b0002', 'ses_v2b', 'assistant', 2, 1765200010000, 1765200018000,
 '{"model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.009,"tokens":{"input":1500,"output":300,"reasoning":50,"cache":{"read":4000,"write":0}},"time":{"created":1765200010000,"firstToken":1765200011000,"completed":1765200018000},"finish":"stop","content":[]}');
INSERT INTO session_message VALUES ('msg_v2b0003', 'ses_v2b', 'assistant', 3, 1765200550000, 1765200556000,
 '{"model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.0038,"tokens":{"input":800,"output":120,"reasoning":0,"cache":{"read":0,"write":0}},"time":{"created":1765200550000,"completed":1765200556000},"finish":"stop","content":[]}');

INSERT INTO session_message VALUES ('msg_v2c0001', 'ses_v2c', 'user', 1, 1765200000000, 1765200000000,
 '{"text":"Add a dark mode toggle to the header and remember the choice per user. CANARY-PROMPT-opencode-v2-0001","content":[]}');
INSERT INTO session_message VALUES ('msg_v2c0002', 'ses_v2c', 'assistant', 2, 1765200010000, 1765200018000,
 '{"model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.009,"tokens":{"input":1500,"output":300,"reasoning":50,"cache":{"read":4000,"write":0}},"time":{"created":1765200010000,"firstToken":1765200011000,"completed":1765200018000},"finish":"stop","content":[]}');
INSERT INTO session_message VALUES ('msg_v2c0005', 'ses_v2c', 'assistant', 5, 1765200100000, 1765200110000,
 '{"model":{"id":"qwen-coder-example-14b","providerID":"lmstudio"},"cost":0,"tokens":{"input":3000,"output":120,"reasoning":0,"cache":{"read":0,"write":0}},"time":{"created":1765200100000,"completed":1765200110000},"finish":"stop","content":[]}');
INSERT INTO session_message VALUES ('msg_v2c0006', 'ses_v2c', 'assistant', 6, 1765200850000, 1765200856000,
 '{"model":{"id":"claude-sonnet-x-example","providerID":"anthropic"},"cost":0.0027,"tokens":{"input":600,"output":70,"reasoning":0,"cache":{"read":0,"write":0}},"time":{"created":1765200850000,"completed":1765200856000},"finish":"stop","content":[]}');

INSERT INTO session_part VALUES ('msg_v2a0002', 'ses_v2a', 0, 'text', NULL, '{"text":"CANARY-OUTPUT-opencode-v2-0001"}');
INSERT INTO session_part VALUES ('msg_v2a0002', 'ses_v2a', 1, 'tool', 'call_FAKE_0001', '{"tool":"read","output":"CANARY-OUTPUT-opencode-v2-tool-0001"}');
-- claude-agent link: content is empty, so the first part with native.sessionID names Claude fixture session S1.
INSERT INTO session_part VALUES ('msg_v2a0011', 'ses_v2a', 0, 'text', NULL, '{"text":"CANARY-OUTPUT-opencode-v2-agent-0001","native":{"sessionID":"11111111-1111-4111-8111-111111111111"}}');
