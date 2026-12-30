/**
 * A board's clock on the host's (contract 02 §5.1): pure, no device, no I/O.
 * Mirrors the Python reference `depz_sensor_sdk.protocol.host_clock`.
 *
 * A board has no crystal: its clock runs up to some hundred ppm off the
 * host's, and not evenly. `HostClock` takes the time syncs of `syncTime` and
 * gives each sample its time on the host clock, with how far that may be off.
 * All `bigint`: exact, and `/` divides toward zero as the contract asks.
 */

import { checkU64, checkUint } from "./wire.js";

/** From one automatic time sync to the next, and the round trips of the first and of each later one. */
export const SYNC_PERIOD_MS = 2000;
export const SYNC_SAMPLES_FIRST = 5;
export const SYNC_SAMPLES = 3;

/** The rate is taken over this many syncs. */
const RATE_SYNCS = 7;
/** And applied this far from the last sync, at most. */
const RATE_HOLD_US = 60_000_000n;
/** A sync that took longer says nothing. */
export const LONGEST_RTT_US = 1_000_000n;
/** How fast the uncertainty grows with the distance from the last sync: 500 ppm, 1 µs in so many. */
const DRIFT_ONE_IN = 1_000_000n / 500n;
/** A sample this far before the first sync, or after its arrival, has no time. */
const STRANGE_US = 5_000_000n;

const US_MAX = 2n ** 53n;
/** Past any uptime: no such time (and int64 arithmetic in the other SDKs). */
const DEVICE_MAX = 2n ** 62n;

/** When a sample was taken, on the host clock `hostNowUs()` reads. */
export interface HostTime {
  us: bigint;
  /** The sample was taken within ± this of `us`. */
  uncertaintyUs: bigint;
}

/** What `HostClock.hostTime` gives: `JSON.stringify` of an item with one writes numbers, a bigint would throw. */
class JsonHostTime implements HostTime {
  constructor(
    readonly us: bigint,
    readonly uncertaintyUs: bigint,
  ) {}

  toJSON(): { us: number; uncertaintyUs: number } {
    return { us: Number(this.us), uncertaintyUs: Number(this.uncertaintyUs) };
  }
}

interface Sync {
  offsetUs: bigint;
  rttUs: bigint;
  hostUs: bigint;
}

const abs = (v: bigint): bigint => (v < 0n ? -v : v);
const min = (a: bigint, b: bigint): bigint => (a < b ? a : b);
const max = (a: bigint, b: bigint): bigint => (a > b ? a : b);

function checkUs(name: string, v: bigint): void {
  if (abs(v) >= US_MAX) throw new RangeError(`${name}: ${v} is not a time in µs`);
}

/** Half the round trip bounds a sync's own error; the drift adds to it. */
function uncertainty(last: Sync, distanceUs: bigint): bigint {
  return (last.rttUs + 1n) / 2n + (distanceUs + DRIFT_ONE_IN - 1n) / DRIFT_ONE_IN;
}

/**
 * The time syncs of one board as a clock: the offset of the last one, carried
 * on at the rate the last seven offsets moved at (contract 02 §5.1). A device
 * opened with `timeSync: "auto"` keeps one itself.
 */
export class HostClock {
  private syncs: Sync[] = [];
  /** Host time of the first sync of this clock. */
  private startedUs = 0n;
  /** Per stream: the last time given. */
  private readonly lastUs = new Map<number, bigint>();

  /**
   * Take a time sync: at `hostUs` the board's clock was `offsetUs` ahead,
   * measured over a round trip of `rttUs`.
   *
   * One that knows less than the clock does already (a round trip slowed by a
   * busy link) is left out; one whose offset moved further than any clock
   * drifts (over 1 %) starts the clock anew.
   */
  synced(offsetUs: bigint, rttUs: bigint, hostUs: bigint): void {
    checkUs("offsetUs", offsetUs);
    checkUs("rttUs", rttUs);
    checkUs("hostUs", hostUs);
    rttUs = max(rttUs, 0n); // a coarse host clock may measure less than nothing
    if (rttUs > LONGEST_RTT_US) return;
    const last = this.syncs.at(-1);
    if (last !== undefined) {
      const elapsed = hostUs - last.hostUs;
      const moved = abs(offsetUs - last.offsetUs);
      if (elapsed <= 0n || moved > elapsed / 100n + (rttUs + last.rttUs) / 2n) this.syncs = [];
      else if ((rttUs + 1n) / 2n > uncertainty(last, elapsed)) return;
    }
    if (this.syncs.length === 0) this.startedUs = hostUs;
    this.syncs.push({ offsetUs, rttUs, hostUs });
    while (this.syncs.length > RATE_SYNCS || hostUs - this.syncs[0]!.hostUs > RATE_HOLD_US) this.syncs.shift();
  }

  /** Forget every sync: the board's clock starts again. */
  restart(): void {
    this.syncs = [];
  }

  /**
   * The host time of the board's `deviceUs`; null before the first sync, and
   * for a value no board's clock reaches (2^62 µs).
   */
  toHostUs(deviceUs: bigint): bigint | null {
    checkU64("deviceUs", deviceUs);
    const first = this.syncs[0];
    const last = this.syncs.at(-1);
    if (first === undefined || last === undefined || deviceUs >= DEVICE_MAX) return null;
    const at = deviceUs - last.offsetUs;
    if (last === first) return at;
    const since = max(-RATE_HOLD_US, min(at - last.hostUs, RATE_HOLD_US));
    return at - ((last.offsetUs - first.offsetUs) * since) / (last.hostUs - first.hostUs);
  }

  /**
   * The time of a sample the board stamped `deviceUs` and that is here at
   * `nowUs`: never after `nowUs`, never before the one given before on the
   * same `stream` (0..255: samples in an order of their own). null before the
   * first sync, and for a time that cannot be this clock's.
   */
  hostTime(deviceUs: bigint, nowUs: bigint, stream = 0): HostTime | null {
    checkUint("stream", stream, 8);
    checkUs("nowUs", nowUs);
    const at = this.toHostUs(deviceUs);
    if (at === null || at < this.startedUs - STRANGE_US || at > nowUs + STRANGE_US) return null;
    const given = this.lastUs.get(stream);
    const us = min(given === undefined ? at : max(at, given), nowUs);
    if (given === undefined || us > given) this.lastUs.set(stream, us);
    const last = this.syncs.at(-1)!;
    return new JsonHostTime(us, uncertainty(last, abs(at - last.hostUs)) + abs(us - at));
  }
}
