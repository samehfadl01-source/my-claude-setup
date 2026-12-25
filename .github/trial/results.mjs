// Prints the tools Claude Code offered, and what each tool call gave back.
import { readFileSync } from "node:fs";
const requests = readFileSync(process.argv[2], "utf8").split("\n").filter(Boolean).map((l) => JSON.parse(l)).filter((r) => r.tools?.length);
console.log("tools:", requests[0].tools.map((t) => t.name).join(" "));
const last = requests.at(-1).messages;
const calls = {};
for (const m of last) for (const c of Array.isArray(m.content) ? m.content : []) {
  if (c.type === "tool_use") calls[c.id] = c;
  if (c.type === "tool_result") {
    const parts = Array.isArray(c.content) ? c.content : [{ type: "text", text: String(c.content) }];
    const text = parts.map((p) => (p.type === "text" ? p.text : `[${p.type} ${p.source?.media_type ?? ""} ${(p.source?.data ?? "").length} characters]`)).join("\n");
    const call = calls[c.tool_use_id];
    console.log(`\n### ${call?.name} ${JSON.stringify(call?.input).slice(-150)}\n${c.is_error ? "ERROR " : ""}${text.slice(0, 700)}`);
  }
}
