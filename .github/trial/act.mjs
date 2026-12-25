// Stands in for the API on this computer only, and asks Claude Code to run the tool calls listed in a JSON file.
import { createServer } from "node:http";
import { appendFileSync, readFileSync } from "node:fs";
const [out, port, plan] = [process.argv[2], Number(process.argv[3]), JSON.parse(readFileSync(process.argv[4], "utf8"))];
let step = 0;
createServer((req, res) => {
  let body = "";
  req.on("data", (c) => (body += c));
  req.on("end", () => {
    if (!req.url.includes("/v1/messages") || req.url.includes("count_tokens")) {
      res.writeHead(200, { "content-type": "application/json" });
      return res.end(JSON.stringify({ input_tokens: 1 }));
    }
    appendFileSync(out, body + "\n");
    const call = JSON.parse(body).tools?.length ? plan[step++] : undefined;
    const ev = (type, data) => res.write(`event: ${type}\ndata: ${JSON.stringify({ type, ...data })}\n\n`);
    res.writeHead(200, { "content-type": "text/event-stream" });
    ev("message_start", { message: { id: "msg_" + step, type: "message", role: "assistant", model: "mock", content: [], stop_reason: null, stop_sequence: null, usage: { input_tokens: 1, output_tokens: 1 } } });
    if (call) {
      ev("content_block_start", { index: 0, content_block: { type: "tool_use", id: "toolu_" + step, name: call.name, input: {} } });
      ev("content_block_delta", { index: 0, delta: { type: "input_json_delta", partial_json: JSON.stringify(call.input) } });
    } else {
      ev("content_block_start", { index: 0, content_block: { type: "text", text: "" } });
      ev("content_block_delta", { index: 0, delta: { type: "text_delta", text: "done" } });
    }
    ev("content_block_stop", { index: 0 });
    ev("message_delta", { delta: { stop_reason: call ? "tool_use" : "end_turn", stop_sequence: null }, usage: { output_tokens: 1 } });
    ev("message_stop", {});
    res.end();
  });
}).listen(port, "127.0.0.1", () => console.log("ready"));
