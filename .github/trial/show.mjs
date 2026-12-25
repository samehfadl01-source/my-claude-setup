// Prints the skill as Claude would read it, and the names in the skill list.
import { readFileSync } from "node:fs";
const texts = [];
const walk = (v) => { if (typeof v === "string") texts.push(v); else if (v && typeof v === "object") Object.values(v).forEach(walk); };
for (const line of readFileSync(process.argv[2], "utf8").split("\n").filter(Boolean)) walk(JSON.parse(line));
const all = texts.join("\n");
for (const m of new Set(all.match(/Base directory for this skill: .*/g) ?? [])) console.log(m);
for (const m of new Set(all.match(/^.*(?:video_qa\.sh|export_social\.sh|new-computer\.md|mix_audio\.sh).*$/gm) ?? [])) console.log("  ", m.slice(0, 260));
console.log("listed:", [...new Set(all.match(/^- (?:creative-studio|hyperframes|remotion|motion-design|creative-director|video-scripting|logo-design):[\w-]+/gm) ?? [])].map((s) => s.slice(2)).join(" "));
