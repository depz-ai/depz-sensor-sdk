/**
 * A board over USB MIDI on Linux, through the kernel's own files (contract 17 §6): `/dev/snd/umpC*D*`
 * (MIDI 2.0, kernel 6.5 or newer) takes Mixed Data Sets, `/dev/snd/midiC*D*` System Exclusive. For a
 * user who may not open the serial port (outside the group `dialout`) but sits at the computer, whose
 * MIDI devices are theirs.
 *
 * While a program has the board's serial port open the board refuses the session, and a program that
 * opens the serial port ends it. Node cannot wait for such a file without holding one of its four file
 * threads, so the link looks every 1 ms while the board talks and every 5 ms while it is silent.
 *
 * Each message opens the file for itself: closing it waits until the kernel has sent the message. The kernel
 * makes room in its buffer before it copies the data there, and a USB transfer that ends in between takes the
 * old bytes instead (contract 17 §6). The call that only waits needs an ioctl, which Node has not.
 */

import {
  accessSync,
  closeSync,
  constants,
  existsSync,
  openSync,
  readdirSync,
  readSync,
  realpathSync,
  writeSync,
} from "node:fs";
import { basename, dirname, join } from "node:path";

import { DepzError } from "../errors.js";
import { encodeMidi, MidiDecoder } from "./midi-codec.js";
import type { SerialTransport, SerialTransportInfo } from "./types.js";
import { KIND_ACK, KIND_BUSY, KIND_CLOSE, KIND_DATA, KIND_OPEN, WEBMIDI_CHUNK } from "./webmidi.js";

const OPEN_TRIES = 4;
const OPEN_AGAIN_MS = 500;
const WRITE_TIMEOUT_MS = 2000;
const sleep = async (ms: number) => new Promise<void>((resolve) => setTimeout(resolve, ms));
const again = (e: unknown) => ["EAGAIN", "EINTR"].includes((e as NodeJS.ErrnoException).code ?? "");

export class NodeMidiTransport implements SerialTransport {
  readonly info: SerialTransportInfo;
  private fd: number | null = null;
  private readonly mds: boolean;
  /**
   * DATA messages the board may have on the way. The kernel keeps 4096 bytes for a reader and drops
   * the rest: a System Exclusive takes at most 96 there, a Mixed Data Set up to 1936.
   */
  private readonly window: number;
  private readonly decoder: MidiDecoder;
  private queue: Uint8Array[] = [];
  private waiter: (() => void) | null = null;
  private timer: ReturnType<typeof setTimeout> | null = null;
  private lastData = 0;
  private opened = false;
  private refused: string | null = null;
  private ended = false;
  private received = 0; // DATA messages, modulo 256
  private acked = 0;
  private sending: Promise<void> = Promise.resolve(); // one message at a time
  private disconnectCbs: Array<() => void> = [];

  constructor(
    private readonly path: string,
    serialNumber?: string,
    private readonly openFile = (p: string, flags: number) => openSync(p, flags | constants.O_NONBLOCK),
  ) {
    this.info = { path, serialNumber };
    this.mds = real(path).startsWith("/dev/snd/umpC");
    this.window = this.mds ? 2 : 32;
    this.decoder = new MidiDecoder(this.mds);
  }

  async open(): Promise<void> {
    this.fd = this.openFile(this.path, constants.O_RDONLY);
    this.look();
    try {
      for (let i = 0; i < OPEN_TRIES && !this.opened; i++) {
        await this.send(KIND_OPEN, Uint8Array.of(this.window));
        const end = Date.now() + OPEN_AGAIN_MS;
        while (!this.opened && !this.refused && !this.ended && Date.now() < end) await sleep(1);
        if (this.refused || this.ended) break;
      }
      if (!this.opened) throw new DepzError(`${this.path}: ${this.refused ?? "no answer over MIDI"}`);
    } catch (e) {
      this.release();
      throw e;
    }
  }

  private look = (): void => {
    if (this.fd === null) return;
    const raw = new Uint8Array(4096);
    try {
      for (;;) {
        const n = readSync(this.fd, raw);
        if (n === 0) return this.end();
        for (const m of this.decoder.feed(raw.subarray(0, n))) this.take(m.kind, m.data);
        this.lastData = Date.now();
        if (n < raw.length) break;
      }
    } catch (e) {
      if (!again(e)) return this.end(); // unplugged
    }
    if (!this.ended) this.timer = setTimeout(this.look, Date.now() - this.lastData < 50 ? 1 : 5);
  };

  private take(kind: number, data: Uint8Array): void {
    if (kind === KIND_OPEN) {
      // to a repeated OPEN too: the board counts from zero again
      this.opened = true;
      this.received = this.acked = 0;
    } else if (!this.opened) {
      // data of a session somebody left open
      if (kind === KIND_BUSY) this.refused = "another program has the serial port of this board open";
    } else if (kind === KIND_CLOSE) {
      this.end();
    } else if (kind === KIND_DATA) {
      this.queue.push(data);
      this.waiter?.();
      this.received = (this.received + 1) & 0xff;
      if (((this.received - this.acked) & 0xff) * 2 >= this.window) {
        this.acked = this.received;
        this.send(KIND_ACK, Uint8Array.of(this.received, this.window)).catch(() => this.end());
      }
    }
  }

  private async send(kind: number, data?: Uint8Array): Promise<void> {
    const message = encodeMidi(this.mds, kind, data);
    const sent = this.sending.then(async () => {
      const end = Date.now() + WRITE_TIMEOUT_MS;
      for (let at = 0; at < message.length; ) {
        if (this.fd === null) throw new Error("port not open");
        let file: number | null = null;
        try {
          file = this.openFile(this.path, constants.O_WRONLY);
          at += writeSync(file, message, at);
        } catch (e) {
          if (!again(e)) throw e;
          if (Date.now() > end) throw new Error(`${this.path}: write timed out`);
          await sleep(1);
        } finally {
          if (file !== null) closeSync(file);
        }
      }
    });
    this.sending = sent.catch(() => {});
    return sent;
  }

  private end(): void {
    if (this.ended) return;
    this.ended = true;
    this.waiter?.();
    const cbs = this.disconnectCbs;
    this.disconnectCbs = [];
    cbs.forEach((cb) => cb());
  }

  async write(data: Uint8Array): Promise<void> {
    if (this.fd === null || this.ended) throw new Error("port not open");
    this.lastData = Date.now(); // an answer is due: look often
    // All of it queued at once: two writes at a time must not mix their pieces.
    const sent: Promise<void>[] = [];
    for (let i = 0; i < data.length; i += WEBMIDI_CHUNK)
      sent.push(this.send(KIND_DATA, data.subarray(i, i + WEBMIDI_CHUNK)));
    await Promise.all(sent);
  }

  async *readable(): AsyncIterableIterator<Uint8Array> {
    for (;;) {
      while (this.queue.length === 0) {
        if (this.ended) return;
        await new Promise<void>((resolve) => (this.waiter = resolve));
        this.waiter = null;
      }
      yield this.queue.shift()!;
    }
  }

  async close(): Promise<void> {
    if (this.fd !== null && !this.ended) await this.send(KIND_CLOSE).catch(() => {});
    this.release();
  }

  private release(): void {
    if (this.timer) clearTimeout(this.timer);
    if (this.fd !== null) closeSync(this.fd);
    this.fd = null;
    this.end();
  }

  onDisconnect(cb: () => void): () => void {
    this.disconnectCbs.push(cb);
    return () => {
      this.disconnectCbs = this.disconnectCbs.filter((c) => c !== cb);
    };
  }
}

// ── which files are the board's ──────────────────────────────────────────────

function real(path: string): string {
  try {
    return realpathSync(path);
  } catch {
    return path;
  }
}

export const isMidiPath = (path: string): boolean =>
  process.platform === "linux" && /^\/dev\/snd\/(ump|midi)C/.test(real(path));

/** The sysfs directory of the USB device a MIDI file or a serial port belongs to. */
function usbDir(path: string): string | null {
  let dir = real(`/sys/class/${isMidiPath(path) ? "sound" : "tty"}/${basename(real(path))}`);
  while (!existsSync(join(dir, "idVendor"))) {
    if (dir === dirname(dir)) return null;
    dir = dirname(dir);
  }
  return dir;
}

/** `midi` is a MIDI file of the board with the serial port `port`. */
export function sameBoard(midi: string, port: string): boolean {
  const usb = isMidiPath(midi) ? usbDir(midi) : null;
  return usb !== null && usb === usbDir(port);
}

function mayOpen(path: string): boolean {
  try {
    accessSync(path, constants.R_OK | constants.W_OK);
    return true;
  } catch {
    return false;
  }
}

/**
 * `port`, or — when it is a serial port this user may not open — a MIDI file of the same board (MIDI
 * 2.0 before 1.0), if this user may open one. For the ports discovery finds; a port the program names
 * is opened as it is.
 */
export function usablePort(port: string): string {
  if (process.platform !== "linux" || !existsSync(port) || mayOpen(port)) return port;
  if (!existsSync("/dev/snd")) return port;
  const files = readdirSync("/dev/snd")
    .map((f) => `/dev/snd/${f}`)
    .filter((f) => mayOpen(f) && sameBoard(f, port));
  return files.sort().pop() ?? port; // "umpC…" sorts after "midiC…"
}
