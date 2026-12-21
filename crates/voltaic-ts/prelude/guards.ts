type __vlt_Guard = (value: unknown) => boolean;
const __vlt_object = (value: unknown): value is { [key: string]: unknown } =>
	typeof value === "object" && value !== null && !Array.isArray(value);
const __vlt_int =
	(low: number, high: number): __vlt_Guard =>
	(value) =>
		typeof value === "number" &&
		Number.isSafeInteger(value) &&
		value >= low &&
		value <= high;
const __vlt_number: __vlt_Guard = (value) => typeof value === "number";
const __vlt_bool: __vlt_Guard = (value) => typeof value === "boolean";
const __vlt_string: __vlt_Guard = (value) => typeof value === "string";
const __vlt_char: __vlt_Guard = (value) =>
	typeof value === "string" && Array.from(value).length === 1;
const __vlt_unit: __vlt_Guard = (value) => value === null;
const __vlt_option =
	(inner: __vlt_Guard): __vlt_Guard =>
	(value) =>
		value === null || inner(value);
const __vlt_array =
	(element: __vlt_Guard): __vlt_Guard =>
	(value) =>
		Array.isArray(value) && value.every((item) => element(item));
const __vlt_tuple =
	(...parts: __vlt_Guard[]): __vlt_Guard =>
	(value) =>
		Array.isArray(value) &&
		value.length === parts.length &&
		parts.every((part, at) => part(value[at]));
const __vlt_map =
	(entry: __vlt_Guard): __vlt_Guard =>
	(value) =>
		__vlt_object(value) && Object.keys(value).every((key) => entry(value[key]));
const __vlt_record =
	(fields: { [key: string]: __vlt_Guard }): __vlt_Guard =>
	(value) =>
		__vlt_object(value) &&
		Object.keys(fields).every((key) => key in value && fields[key](value[key]));
const __vlt_tag =
	(name: string): __vlt_Guard =>
	(value) =>
		value === name;
const __vlt_variant =
	(name: string, payload: __vlt_Guard): __vlt_Guard =>
	(value) =>
		__vlt_object(value) &&
		Object.keys(value).length === 1 &&
		name in value &&
		payload(value[name]);
const __vlt_any =
	(...cases: __vlt_Guard[]): __vlt_Guard =>
	(value) =>
		cases.some((held) => held(value));
