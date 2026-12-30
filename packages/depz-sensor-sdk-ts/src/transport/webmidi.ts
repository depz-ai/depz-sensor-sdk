/**
 * A DEPZ board over Web MIDI, shaped as a Web Serial port (contract 17).
 *
 * Boards whose firmware has the USB MIDI function (see the contract) offer it
 * next to their serial port. It is for the browsers and systems where a page
 * cannot have the serial port: no Web Serial at all, or a Linux user who may
 * not open serial ports (not in the `dialout` group; MIDI devices belong to
 * whoever sits at the computer). `WebMidiPort` offers the `WebSerialPortLike`
 * surface, as `WebUsbSerialPort` does, so `WebSerialTransport`, discovery and
 * every device class run over it unchanged.
 *
 * The board's byte stream travels in MIDI SysEx messages. The board has one
 * byte link: while a program holds its serial port, `open` here is refused,
 * and a program that opens the serial port ends the MIDI session (the port
 * then reports a disconnect). The bootloader has the same MIDI function since
 * BOOTDEPZ_v1.30, so firmware updates work here too.
 *
 * MIDI ports carry no USB ids, only a name. The model is read from the name,
 * which is the board's USB product name.
 */

import { DEPZ_USB_MODELS, DEPZ_VID } from "../protocol/usb-ids.js";
import type { WebSerialPortLike } from "./webserial.js";

// ── the Web MIDI surface used here ───────────────────────────────────────────

interface MidiPortBase {
  readonly id: string;
  readonly name?: string | null;
  readonly manufacturer?: string | null;
  readonly state: "connected" | "disconnected";
  open(): Promise<unknown>;
  close(): Promise<unknown>;
}

export interface MidiInputLike extends MidiPortBase {
  onmidimessage: ((ev: { data: Uint8Array | null }) => void) | null;
}

export interface MidiOutputLike extends MidiPortBase {
  send(data: Uint8Array): void;
}

export interface MidiAccessLike {
  readonly inputs: { values(): Iterable<MidiInputLike> };
  readonly outputs: { values(): Iterable<MidiOutputLike> };
  addEventListener(type: "statechange", cb: (ev: unknown) => void): void;
  removeEventListener(type: "statechange", cb: (ev: unknown) => void): void;
}

interface NavigatorMidiLike {
  requestMIDIAccess?(opts: { sysex: boolean }): Promise<MidiAccessLike>;
}

/** Feature-detect Web MIDI in the current environment. */
export function isWebMidiSupported(): boolean {
  const nav = globalThis.navigator as unknown as NavigatorMidiLike | undefined;
  return typeof nav?.requestMIDIAccess === "function";
}

// ── messages (contract 17 §2, §4) ────────────────────────────────────────────────

const HEAD = [0xf0, 0x7d, 0x44, 0x5a] as const;
export const KIND_DATA = 1;
export const KIND_OPEN = 2;
export const KIND_CLOSE = 3;
export const KIND_BUSY = 4;
export const KIND_ACK = 5;

/** Bytes of the stream one DATA message to the board carries. */
export const WEBMIDI_CHUNK = 512;
/** The board answers OPEN within one pass of its main loop; a system may be slower to open the port. */
export const WEBMIDI_OPEN_TIMEOUT_MS = 2000;
/**
 * OPEN is sent again until the answer comes: on Windows the browser reports an input open before it
 * listens, and the first answer can be lost.
 */
const OPEN_AGAIN_MS = 200;

/** One DEPZ SysEx message: every 7 bytes as a byte of their high bits and their low 7 bits. */
export function encodeMidiMessage(kind: number, data: Uint8Array = new Uint8Array(0)): Uint8Array {
  const out = new Uint8Array(HEAD.length + 2 + data.length + Math.ceil(data.length / 7));
  out.set(HEAD);
  out[HEAD.length] = kind;
  let at = HEAD.length + 1;
  for (let i = 0; i < data.length; i += 7) {
    const group = data.subarray(i, i + 7);
    let high = 0;
    group.forEach((b, k) => {
      high |= (b >> 7) << k;
      out[at + 1 + k] = b & 0x7f;
    });
    out[at] = high;
    at += 1 + group.length;
  }
  out[at] = 0xf7;
  return out;
}

/** The message in `msg` (a whole SysEx, F0…F7), or null when it is not a DEPZ one. */
export function decodeMidiMessage(msg: Uint8Array): { kind: number; data: Uint8Array } | null {
  const end = msg.length - 1;
  if (end <= HEAD.length || msg[end] !== 0xf7 || HEAD.some((b, i) => msg[i] !== b)) return null;
  const body = msg.subarray(HEAD.length + 1, end);
  const data = new Uint8Array(body.length - Math.ceil(body.length / 8));
  let n = 0;
  for (let i = 0; i < body.length; i += 8) {
    const high = body[i]!;
    for (let k = 1; k < 8 && i + k < body.length; k++)
      data[n++] = body[i + k]! | (((high >> (k - 1)) & 1) << 7);
  }
  return { kind: msg[HEAD.length]!, data };
}

// ── the port ─────────────────────────────────────────────────────────────────

const isDepzName = (name: string | null | undefined): name is string =>
  !!name && /\bDEPZ\b/.test(name);

/** A port's name without the pin number that Windows may add: " [0]" to the output, " [1]" to the input. */
const boardName = (name: string | null | undefined): string => (name ?? "").replace(/ \[\d+\]$/, "");

/** The production PID of the model named in a board's USB product name. */
function pidOfName(name: string): number | undefined {
  const upper = name.toUpperCase();
  let best: number | undefined;
  let length = 0;
  for (const [pid, model] of Object.entries(DEPZ_USB_MODELS)) {
    if (model.name.length > length && upper.includes(model.name.toUpperCase())) {
      best = Number(pid);
      length = model.name.length;
    }
  }
  return best;
}

/**
 * How many DATA messages all boards together may have on the way. Chrome on Linux has one queue of 200
 * events for all MIDI input and drops what does not fit; a message of a board takes up to 16.
 * Android has no such queue, and its slow answers would make a window cost most of the speed: 0, no limit.
 */
const WINDOW_TOTAL = 10;
const live = new Set<WebMidiPort>();
const windowOfEach = (): number =>
  /Android/.test(globalThis.navigator?.userAgent ?? "")
    ? 0
    : Math.max(2, Math.floor(WINDOW_TOTAL / Math.max(1, live.size)));

/** The number of open boards changed: each hears its new window. */
function shareWindow(): void {
  for (const p of live) {
    try {
      p.ack();
    } catch {
      /* that board is going away: its own port reports it */
    }
  }
}

export class WebMidiPort implements WebSerialPortLike {
  readable: ReadableStream<Uint8Array> | null = null;
  writable: WritableStream<Uint8Array> | null = null;
  private input: MidiInputLike | null = null;
  private feed: ReadableStreamDefaultController<Uint8Array> | null = null;
  private stateListener: (() => void) | null = null;
  private busy = false;
  private listeners = new Set<() => void>();
  private received = 0; // DATA messages, modulo 256
  private acked = 0;

  constructor(
    private readonly access: MidiAccessLike,
    readonly output: MidiOutputLike,
  ) {}

  /** The board's name, as the system gives it to its MIDI port. */
  get name(): string {
    return boardName(this.output.name);
  }

  getInfo(): { usbVendorId?: number; usbProductId?: number } {
    const usbProductId = pidOfName(this.name);
    return usbProductId === undefined ? {} : { usbVendorId: DEPZ_VID, usbProductId };
  }

  async open(): Promise<void> {
    if (this.busy) throw new Error("port already open");
    this.busy = true;
    live.add(this);
    this.received = this.acked = 0;
    shareWindow();
    // Two boards of a model may have the same name (Windows cuts it before the
    // serial number): the input that answers is this board's.
    const inputs = [...this.access.inputs.values()].filter(
      (i) => boardName(i.name) === boardName(this.output.name),
    );
    try {
      this.readable = new ReadableStream<Uint8Array>({ start: (c) => void (this.feed = c) });
      await this.output.open();
      this.input = await this.handshake(inputs);
      for (const other of inputs) if (other !== this.input) await release(other);
    } catch (e) {
      this.end();
      for (const i of inputs) await release(i);
      await this.output.close().catch(() => {});
      live.delete(this);
      shareWindow();
      this.busy = false;
      throw e;
    }
    this.writable = new WritableStream<Uint8Array>({ write: (data) => this.write(data) });
    this.stateListener = () => {
      if (this.output.state === "disconnected" || this.input?.state === "disconnected") this.lost();
    };
    this.access.addEventListener("statechange", this.stateListener);
  }

  private async handshake(inputs: MidiInputLike[]): Promise<MidiInputLike> {
    return new Promise((resolve, reject) => {
      const timer = setTimeout(
        () => settle(() => reject(new Error(`${this.name}: no answer over MIDI`))),
        WEBMIDI_OPEN_TIMEOUT_MS,
      );
      let again: ReturnType<typeof setInterval> | undefined;
      let settled = false;
      const settle = (f: () => void): void => {
        settled = true;
        clearTimeout(timer);
        clearInterval(again);
        f();
      };
      let answered: MidiInputLike | null = null;
      const listen = async (input: MidiInputLike): Promise<void> => {
        input.onmidimessage = (ev) => {
          const m = ev.data && decodeMidiMessage(ev.data);
          if (!m) return;
          if (answered === null) {
            // Before the answer: data of a session that a dead page left open.
            if (m.kind === KIND_OPEN) {
              answered = input;
              settle(() => resolve(input));
            } else if (m.kind === KIND_BUSY) {
              settle(() =>
                reject(
                  new Error(`${this.name}: another program holds the serial port of this board`),
                ),
              );
            }
          } else if (answered === input) {
            if (m.kind === KIND_DATA) this.take(m.data);
            else if (m.kind === KIND_CLOSE) this.lost();
            // The answer to a repeated OPEN: the board counts from zero again.
            else if (m.kind === KIND_OPEN) this.received = this.acked = 0;
          }
        };
        await input.open();
      };
      Promise.all(inputs.map(listen))
        .then(() => {
          const ask = (): void =>
            this.output.send(encodeMidiMessage(KIND_OPEN, new Uint8Array([windowOfEach()])));
          if (settled) return;
          again = setInterval(() => {
            try {
              ask();
            } catch (e) {
              settle(() => reject(e instanceof Error ? e : new Error(String(e))));
            }
          }, OPEN_AGAIN_MS);
          ask();
        })
        .catch((e: unknown) => settle(() => reject(e instanceof Error ? e : new Error(String(e)))));
    });
  }

  private take(data: Uint8Array): void {
    this.received = (this.received + 1) & 0xff;
    const window = windowOfEach();
    if (window > 0 && ((this.received - this.acked) & 0xff) * 2 >= window) this.ack();
    this.feed?.enqueue(data);
  }

  /** @internal Tells the board what has arrived and how much more it may send (contract 17 §4). */
  ack(): void {
    if (this.feed === null || this.input === null) return;
    this.acked = this.received;
    this.output.send(encodeMidiMessage(KIND_ACK, new Uint8Array([this.received, windowOfEach()])));
  }

  private write(data: Uint8Array): void {
    if (this.feed === null) throw new Error("the MIDI session is over");
    for (let i = 0; i < data.length; i += WEBMIDI_CHUNK) {
      this.output.send(encodeMidiMessage(KIND_DATA, data.subarray(i, i + WEBMIDI_CHUNK)));
    }
  }

  /** The session ended on the board's side: the reader gets the end of the stream. */
  private lost(): void {
    if (this.feed === null) return;
    this.end();
    for (const cb of [...this.listeners]) cb();
  }

  private end(): void {
    const feed = this.feed;
    this.feed = null;
    try {
      feed?.close();
    } catch {
      /* cancelled by the reader */
    }
  }

  async close(): Promise<void> {
    if (!this.busy) return;
    if (this.stateListener) this.access.removeEventListener("statechange", this.stateListener);
    this.stateListener = null;
    const alive = this.feed !== null && this.output.state === "connected";
    this.end();
    this.readable = null;
    this.writable = null;
    try {
      if (alive) this.output.send(encodeMidiMessage(KIND_CLOSE));
    } catch {
      /* already gone */
    }
    if (this.input) await release(this.input);
    this.input = null;
    await this.output.close().catch(() => {});
    live.delete(this);
    shareWindow();
    this.busy = false;
  }

  addEventListener(_type: "disconnect", cb: () => void): void {
    this.listeners.add(cb);
  }

  removeEventListener(_type: "disconnect", cb: () => void): void {
    this.listeners.delete(cb);
  }
}

async function release(input: MidiInputLike): Promise<void> {
  input.onmidimessage = null;
  await input.close().catch(() => {});
}

// ── discovery ────────────────────────────────────────────────────────────────

let accessPromise: Promise<MidiAccessLike> | null = null;
/** The same output always maps to the same port object (the viewer dedups by identity). */
const ports = new WeakMap<MidiOutputLike, WebMidiPort>();

/**
 * The page's MIDI access, asked for once. The browser shows its permission
 * question the first time (SysEx needs it), so call it from a user gesture.
 * Rejects when the person refuses.
 */
async function midiAccess(): Promise<MidiAccessLike> {
  if (!isWebMidiSupported()) throw new Error("Web MIDI is not available in this browser");
  const nav = globalThis.navigator as unknown as Required<NavigatorMidiLike>;
  accessPromise ??= nav.requestMIDIAccess({ sysex: true }).catch((e: unknown) => {
    accessPromise = null;
    throw e;
  });
  return accessPromise;
}

function portsOf(access: MidiAccessLike): WebMidiPort[] {
  const found: WebMidiPort[] = [];
  for (const output of access.outputs.values()) {
    if (output.state !== "connected" || !isDepzName(output.name)) continue;
    let port = ports.get(output);
    if (!port) ports.set(output, (port = new WebMidiPort(access, output)));
    found.push(port);
  }
  return found;
}

/**
 * The boards attached now that offer MIDI. Unlike Web Serial and WebUSB there
 * is no chooser: one permission question, then every board is listed.
 */
export async function listWebMidiPorts(): Promise<WebMidiPort[]> {
  return portsOf(await midiAccess());
}

/** Watch boards being plugged in. Needs the permission already given; returns an unsubscribe function. */
export async function watchWebMidiConnect(cb: (port: WebMidiPort) => void): Promise<() => void> {
  const access = await midiAccess();
  let known = new Set(portsOf(access));
  const handler = (): void => {
    const now = new Set(portsOf(access));
    const fresh = [...now].filter((p) => !known.has(p));
    known = now;
    for (const p of fresh) cb(p);
  };
  access.addEventListener("statechange", handler);
  return () => access.removeEventListener("statechange", handler);
}
