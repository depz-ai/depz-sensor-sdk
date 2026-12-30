/**
 * The byte link's messages as streams (contract 17 §2): System Exclusive as a MIDI 1.0 byte stream,
 * or Mixed Data Sets, whose words are in the machine's byte order.
 */

import { decodeMidiMessage, encodeMidiMessage } from "./webmidi.js";

const SET_HEAD = [0x0001_0001, 0x007d_0000, 0x445a_0000] as const;
const WORDS = [1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4]; // of a packet, by message type
const LITTLE_ENDIAN = new Uint8Array(new Uint32Array([1]).buffer)[0] === 1;

export interface MidiMessage {
  kind: number;
  data: Uint8Array;
}

/** One message; at most 65519 bytes of data. */
export function encodeMidi(mds: boolean, kind: number, data: Uint8Array = new Uint8Array(0)): Uint8Array {
  if (!mds) return encodeMidiMessage(kind, data);
  const packets = Math.ceil(data.length / 14);
  const big = new Uint8Array(16 + 16 * packets);
  const view = new DataView(big.buffer);
  view.setUint32(0, 0x5080_0000 + data.length + 16);
  SET_HEAD.forEach((w, i) => view.setUint32(4 + 4 * i, w));
  big[15] = kind;
  for (let i = 0; i < packets; i++) {
    big.set([0x50, 0x90], 16 + 16 * i);
    big.set(data.subarray(14 * i, 14 * i + 14), 18 + 16 * i);
  }
  return swapWords(big);
}

/** 32-bit words, most significant byte first ↔ the machine's order. */
export function swapWords(b: Uint8Array): Uint8Array {
  return LITTLE_ENDIAN ? b.map((_, i) => b[i ^ 3]!) : b.slice();
}

export class MidiDecoder {
  private body: number[] | null = null; // System Exclusive: from F0 on; a set: its data
  private packet: number[] = [];
  private set = { id: 0, kind: 0, size: 0 };

  constructor(private readonly mds: boolean) {}

  /** The messages that end in the next piece of the stream, a piece of any size. */
  feed(chunk: Uint8Array): MidiMessage[] {
    const found: MidiMessage[] = [];
    for (const b of chunk) {
      const m = this.mds ? this.packetByte(b) : this.sysexByte(b);
      if (m) found.push(m);
    }
    return found;
  }

  private sysexByte(b: number): MidiMessage | null {
    if (b >= 0xf8) return null; // real-time messages may stand inside a System Exclusive
    const open = this.body;
    if (b < 0x80) {
      open?.push(b);
      return null;
    }
    this.body = b === 0xf0 ? [b] : null;
    return b === 0xf7 && open ? decodeMidiMessage(Uint8Array.from([...open, b])) : null;
  }

  private packetByte(b: number): MidiMessage | null {
    this.packet.push(b);
    if (this.packet.length % 4 !== 0) return null;
    const p = swapWords(Uint8Array.from(this.packet)); // most significant byte first
    if (p.length < 4 * WORDS[p[0]! >> 4]!) return null;
    this.packet = [];
    if (p[0]! >> 4 !== 5) return null;
    const status = p[1]! >> 4;
    const id = p[1]! & 15;
    if (status === 8) {
      const v = new DataView(p.buffer);
      const size = v.getUint16(2) - 16; // it counts the header
      const ours =
        size >= 0 &&
        v.getUint32(4) === SET_HEAD[0] &&
        v.getUint32(8) === SET_HEAD[1] &&
        v.getUint32(12) - p[15]! === SET_HEAD[2];
      this.body = ours ? [] : null;
      this.set = { id, kind: p[15]!, size };
    } else if (status === 9 && this.body && id === this.set.id) {
      this.body.push(...p.subarray(2, 2 + Math.min(14, this.set.size - this.body.length)));
    } else {
      return null;
    }
    if (this.body?.length !== this.set.size) return null;
    const data = Uint8Array.from(this.body);
    this.body = null;
    return { kind: this.set.kind, data };
  }
}
