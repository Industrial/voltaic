// The TypeScript half of the round trip (Industrial/voltaic#56, AC 2). The Rust
// half is tests/roundtrip.rs, which explains the two carried files.
//
// For every value of tests/golden/contract.vlt.md:
//
//   1. the line serde wrote (tests/roundtrip/rust.jsonl) passes the guard and
//      parses to the value typed below;
//   2. JSON.stringify of that typed value is the line of
//      tests/roundtrip/typescript.jsonl, which serde decodes on the Rust side.
//
// scripts/ts-check.sh sets VOLTAIC_TS_ROUNDTRIP to tests/roundtrip. With
// VOLTAIC_UPDATE set it rewrites typescript.jsonl and then fails.
import {
	isLevel,
	isMarker,
	isMeters,
	isOrder,
	isOutcome,
	isPage,
	isPair,
	isPercent,
	isPoint,
	isRow,
	isShape,
	isTree,
	Level,
	Marker,
	Meters,
	Order,
	Outcome,
	Page,
	Pair,
	Percent,
	Point,
	Row,
	Shape,
	Tree,
} from "../golden/contract";

declare function require(name: string): {
	readFileSync(path: string, encoding: string): string;
	writeFileSync(path: string, text: string): void;
};
declare const process: { env: { [key: string]: string | undefined } };

type Guard = (value: unknown) => boolean;
const isNumber: Guard = (value) => typeof value === "number";
const isBool: Guard = (value) => typeof value === "boolean";
const isString: Guard = (value) => typeof value === "string";

const point: Point = { x: 1.5, y: -2 };
const meters: Meters = 42;
const marker: Marker = null;
const percent: Percent = 100;
const level: Level = "Mid";
const shapeDot: Shape = "Dot";
const shapeCircle: Shape = { Circle: 2.5 };
const shapeSegment: Shape = { Segment: [point, { x: 3, y: 4 }] };
const shapeRect: Shape = { Rect: { wide: 2, tall: 3.5 } };
const tree: Tree = { Node: ["Leaf", { Node: ["Leaf", "Leaf"] }] };
const pair: Pair = [7, "seven"];
const page: Page<number, boolean> = {
	items: [1, 2, 255],
	next: 3,
	label: true,
};
const row: Row<Point> = {
	items: [point, { x: 0, y: 0.25 }],
	next: null,
	label: "points",
};
const outcomeDone: Outcome<Point, string> = { Done: point };
const outcomeFailed: Outcome<Point, string> = {
	Failed: { code: 404, detail: "gone" },
};
const outcomePending: Outcome<number, number> = "Pending";
const order: Order = {
	id: 7,
	level: "High",
	length: 9007199254740991,
	done: 40,
	marker: null,
	note: 'a "quoted" note\n',
	tags: ["a", "b"],
	stock: { bolts: -3, nuts: 12 },
	pair: [1, "one"],
	initial: "é",
	shipped: false,
	shape: shapeSegment,
	tree,
	nothing: null,
	rows: row,
	result: { Done: ["Low", "High"] },
};

const cases: Array<[string, Guard, unknown]> = [
	["point", isPoint, point],
	["meters", isMeters, meters],
	["marker", isMarker, marker],
	["percent", isPercent, percent],
	["level", isLevel, level],
	["shape_dot", isShape, shapeDot],
	["shape_circle", isShape, shapeCircle],
	["shape_segment", isShape, shapeSegment],
	["shape_rect", isShape, shapeRect],
	["tree", isTree, tree],
	["pair", isPair, pair],
	["page", (value) => isPage(value, isNumber, isBool), page],
	["row", (value) => isRow(value, isPoint), row],
	["outcome_done", (value) => isOutcome(value, isPoint, isString), outcomeDone],
	[
		"outcome_failed",
		(value) => isOutcome(value, isPoint, isString),
		outcomeFailed,
	],
	[
		"outcome_pending",
		(value) => isOutcome(value, isNumber, isNumber),
		outcomePending,
	],
	["order", isOrder, order],
];

// Key order is not part of a JSON value, so two values are compared with their keys sorted.
const sorted = (value: unknown): unknown => {
	if (Array.isArray(value)) {
		return value.map(sorted);
	}
	if (typeof value === "object" && value !== null) {
		const held = value as { [key: string]: unknown };
		const out: { [key: string]: unknown } = {};
		for (const key of Object.keys(held).sort()) {
			out[key] = sorted(held[key]);
		}
		return out;
	}
	return value;
};
const same = (left: unknown, right: unknown): boolean =>
	JSON.stringify(sorted(left)) === JSON.stringify(sorted(right));

const fs = require("fs");
const dir = process.env["VOLTAIC_TS_ROUNDTRIP"];
if (dir === undefined) {
	throw new Error("VOLTAIC_TS_ROUNDTRIP should name tests/roundtrip");
}
const carried = (name: string): Array<[string, string]> =>
	fs
		.readFileSync(`${dir}/${name}`, "utf8")
		.split("\n")
		.filter((line) => line.length > 0)
		.map((line): [string, string] => {
			const at = line.indexOf("\t");
			return [line.slice(0, at), line.slice(at + 1)];
		});

const failures: string[] = [];

const fromRust = carried("rust.jsonl");
if (fromRust.length !== cases.length) {
	failures.push(
		`rust.jsonl carries ${fromRust.length} values, and ${cases.length} are expected`,
	);
}
fromRust.forEach(([name, json], at) => {
	const found = cases[at];
	if (found === undefined || found[0] !== name) {
		failures.push(`rust.jsonl line ${at + 1} is \`${name}\`, out of order`);
		return;
	}
	const decoded: unknown = JSON.parse(json);
	if (!found[1](decoded)) {
		failures.push(
			`the guard rejects what serde wrote for \`${name}\`: ${json}`,
		);
	}
	if (!same(decoded, found[2])) {
		failures.push(`serde's \`${name}\` is not the TypeScript value: ${json}`);
	}
});

const written = cases
	.map(([name, , value]) => `${name}\t${JSON.stringify(value)}\n`)
	.join("");
for (const [name, guard, value] of cases) {
	if (!guard(JSON.parse(JSON.stringify(value)))) {
		failures.push(`the guard rejects the TypeScript value \`${name}\``);
	}
}
if (process.env["VOLTAIC_UPDATE"] !== undefined) {
	fs.writeFileSync(`${dir}/typescript.jsonl`, written);
	throw new Error(
		"rewrote typescript.jsonl: review the diff rather than absorbing it",
	);
}
if (fs.readFileSync(`${dir}/typescript.jsonl`, "utf8") !== written) {
	failures.push(
		"typescript.jsonl is not what JSON.stringify writes for the values; rerun with VOLTAIC_UPDATE=1",
	);
}

if (failures.length > 0) {
	throw new Error(failures.join("\n"));
}
console.log(
	`roundtrip: ${cases.length} values decoded from serde's JSON, and encoded for serde`,
);
