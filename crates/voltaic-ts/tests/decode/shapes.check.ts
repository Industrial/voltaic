// Runs each guard in tests/golden/shapes.ts over JSON written the way serde's
// default (externally tagged) encoding writes the matching Rust value, and
// over values serde would never write. Industrial/voltaic#56.
//
// scripts/ts-check.sh compiles this with `tsc --strict` and runs it with node;
// a failed expectation throws, so the process exits non-zero.
import {
	isLevel,
	isMarker,
	isOrder,
	isPercent,
	isPoint,
	isShape,
	isTree,
} from "../golden/shapes";

const cases: Array<[string, (value: unknown) => boolean, string, boolean]> = [
	["Point", isPoint, '{"x":1.5,"y":-2}', true],
	["Point", isPoint, '{"x":1.5}', false],
	["Marker", isMarker, "null", true],
	["Percent", isPercent, "100", true],
	["Percent", isPercent, "101", false],
	["Percent", isPercent, "50.5", false],
	["Level", isLevel, '"Mid"', true],
	["Level", isLevel, '"Middle"', false],
	["Shape", isShape, '"Dot"', true],
	["Shape", isShape, '{"Circle":2.0}', true],
	["Shape", isShape, '{"Segment":[{"x":0,"y":0},{"x":1,"y":1}]}', true],
	["Shape", isShape, '{"Rect":{"wide":2,"tall":3}}', true],
	["Shape", isShape, '{"Rect":{"wide":2,"tall":3},"Dot":null}', false],
	["Shape", isShape, '{"Circle":"2"}', false],
	["Tree", isTree, '{"Node":["Leaf",{"Node":["Leaf","Leaf"]}]}', true],
	["Tree", isTree, '{"Node":["Leaf"]}', false],
	[
		"Order",
		isOrder,
		'{"id":7,"level":"High","done":40,"note":null,"tags":["a","b"],"stock":{"bolts":-3},' +
			'"pair":[1,"one"],"initial":"é","shipped":false,"shape":"Dot","nothing":null}',
		true,
	],
	[
		"Order",
		isOrder,
		'{"id":-7,"level":"High","done":40,"note":null,"tags":[],"stock":{},' +
			'"pair":[1,"one"],"initial":"ab","shipped":false,"shape":"Dot","nothing":null}',
		false,
	],
];

let failed = 0;
for (const [name, guard, json, expected] of cases) {
	if (guard(JSON.parse(json)) !== expected) {
		failed += 1;
		console.error(`is${name}(${json}) should be ${expected}`);
	}
}
if (failed > 0) {
	throw new Error(`${failed} of ${cases.length} decode expectations failed`);
}
console.log(`decode: ${cases.length} expectations held`);
