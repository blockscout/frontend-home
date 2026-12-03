import { isRecord } from './guards';

export type JsonObject = Readonly<Record<string, unknown>>;

type Guard<TValue> = (value: unknown) => value is TValue;

export interface JsonConfigReader {
  readonly fail: (message: string) => never;
  readonly parseObject: (jsonText: string, knownKeys: ReadonlySet<string>) => JsonObject;
  readonly rejectUnknownKeys: (object: JsonObject, knownKeys: ReadonlySet<string>, keyPrefix: string) => void;
  // `expected` completes the sentence "<key> must be …".
  readonly readRequired: <TValue>(raw: JsonObject, key: string, isValid: Guard<TValue>, expected: string) => TValue;
  readonly readOptional: <TValue>(raw: JsonObject, key: string, isValid: Guard<TValue>, expected: string) => TValue | undefined;
}

// Every failure throws an Error whose message starts with the name of the config file.
export function createJsonConfigReader(configFile: string): JsonConfigReader {
  function fail(message: string): never {
    throw new Error(`${ configFile }: ${ message }`);
  }

  function rejectUnknownKeys(object: JsonObject, knownKeys: ReadonlySet<string>, keyPrefix: string): void {
    const unknownKey = Object.keys(object).find((key) => !knownKeys.has(key));
    if (unknownKey !== undefined) fail(`unknown key ${ keyPrefix }${ unknownKey }`);
  }

  function parseObject(jsonText: string, knownKeys: ReadonlySet<string>): JsonObject {
    const raw: unknown = JSON.parse(jsonText);
    if (!isRecord(raw)) return fail('must be an object');
    rejectUnknownKeys(raw, knownKeys, '');
    return raw;
  }

  function readOptional<TValue>(raw: JsonObject, key: string, isValid: Guard<TValue>, expected: string): TValue | undefined {
    const value = raw[key];
    if (value === undefined) return undefined;
    if (!isValid(value)) return fail(`${ key } must be ${ expected }`);
    return value;
  }

  function readRequired<TValue>(raw: JsonObject, key: string, isValid: Guard<TValue>, expected: string): TValue {
    const value = raw[key];
    if (value === undefined) return fail(`${ key } is required`);
    if (!isValid(value)) return fail(`${ key } must be ${ expected }`);
    return value;
  }

  return { fail, parseObject, rejectUnknownKeys, readRequired, readOptional };
}
