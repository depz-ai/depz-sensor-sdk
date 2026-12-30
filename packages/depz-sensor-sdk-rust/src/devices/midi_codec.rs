//! The messages of the byte link over MIDI (contract 17 §2), as System Exclusive or as Mixed Data
//! Sets.

pub const DATA: u8 = 1;
pub const OPEN: u8 = 2;
pub const CLOSE: u8 = 3;
pub const BUSY: u8 = 4;
pub const ACK: u8 = 5;

const HEAD: [u8; 3] = [0x7D, 0x44, 0x5A]; // the "development" manufacturer id, "DZ"
const SET_HEAD: [u32; 3] = [0x0001_0001, 0x007D_0000, 0x445A_0000];

/// One message as System Exclusive: every 7 bytes as a byte of their high bits and their low 7 bits.
pub fn encode_sysex(kind: u8, data: &[u8]) -> Vec<u8> {
    let mut out = vec![0xF0];
    out.extend(HEAD);
    out.push(kind);
    for group in data.chunks(7) {
        out.push(
            group
                .iter()
                .enumerate()
                .fold(0, |high, (k, b)| high | (b >> 7) << k),
        );
        out.extend(group.iter().map(|b| b & 0x7F));
    }
    out.push(0xF7);
    out
}

/// One message as a Mixed Data Set, its words in the machine's byte order; at most 65519 bytes of
/// data.
pub fn encode_mds(kind: u8, data: &[u8]) -> Vec<u8> {
    let mut words = vec![
        0x5080_0000 | (data.len() as u32 + 16),
        SET_HEAD[0],
        SET_HEAD[1],
        SET_HEAD[2] | u32::from(kind),
    ];
    for part in data.chunks(14) {
        let mut packet = [0u8; 16];
        packet[..2].copy_from_slice(&[0x50, 0x90]);
        packet[2..2 + part.len()].copy_from_slice(part);
        words.extend(
            packet
                .chunks(4)
                .map(|w| u32::from_be_bytes([w[0], w[1], w[2], w[3]])),
        );
    }
    words.iter().flat_map(|w| w.to_ne_bytes()).collect()
}

/// A message: its kind and data.
pub type Message = (u8, Vec<u8>);

/// The messages in a stream of either form, in pieces of any size.
#[derive(Default)]
pub struct Decoder {
    mds: bool,
    /// System Exclusive: what came after F0. A set: its data.
    body: Option<Vec<u8>>,
    raw: Vec<u8>, // a set: the bytes of the packet being filled
    id: u32,
    kind: u8,
    size: usize,
}

impl Decoder {
    pub fn new(mds: bool) -> Decoder {
        Decoder {
            mds,
            ..Decoder::default()
        }
    }

    pub fn feed(&mut self, chunk: &[u8]) -> Vec<Message> {
        let mut out = Vec::new();
        for &b in chunk {
            if self.mds {
                self.packet_byte(b, &mut out);
            } else {
                self.sysex_byte(b, &mut out);
            }
        }
        out
    }

    fn sysex_byte(&mut self, b: u8, out: &mut Vec<Message>) {
        match b {
            0xF8..=0xFF => {} // real-time messages may stand inside a System Exclusive
            0xF0 => self.body = Some(Vec::new()),
            0xF7 => {
                let Some(body) = self.body.take() else { return };
                if body.len() > 3 && body.starts_with(&HEAD) {
                    let data = body[4..]
                        .chunks(8)
                        .flat_map(|g| {
                            let high = g[0];
                            (g[1..].iter().enumerate()).map(move |(k, b)| b | (high >> k & 1) << 7)
                        })
                        .collect();
                    out.push((body[3], data));
                }
            }
            0x80.. => self.body = None,
            _ => {
                if let Some(body) = &mut self.body {
                    body.push(b);
                }
            }
        }
    }

    fn packet_byte(&mut self, b: u8, out: &mut Vec<Message>) {
        const WORDS: [usize; 16] = [1, 1, 1, 2, 2, 4, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4]; // by message type
        self.raw.push(b);
        if !self.raw.len().is_multiple_of(4) {
            return;
        }
        let mut w = [0u32; 4];
        for (w, b) in w.iter_mut().zip(self.raw.chunks(4)) {
            *w = u32::from_ne_bytes([b[0], b[1], b[2], b[3]]);
        }
        let kind = (w[0] >> 28) as usize;
        if self.raw.len() < 4 * WORDS[kind] {
            return;
        }
        self.raw.clear();
        if kind != 5 {
            return;
        }
        let id = w[0] >> 16 & 15;
        match (w[0] >> 20 & 15, &mut self.body) {
            (8, _) => {
                let size = (w[0] & 0xFFFF) as usize; // it counts the header
                let ours =
                    size >= 16 && w[1..3] == SET_HEAD[..2] && w[3] & 0xFFFF_FF00 == SET_HEAD[2];
                self.body = ours.then(Vec::new);
                self.id = id;
                self.kind = w[3] as u8;
                self.size = size.saturating_sub(16);
            }
            (9, Some(body)) if id == self.id => {
                let bytes = w.iter().flat_map(|w| w.to_be_bytes());
                body.extend(bytes.skip(2).take(14.min(self.size - body.len())));
            }
            _ => return,
        }
        if self.body.as_ref().is_some_and(|b| b.len() == self.size) {
            out.push((self.kind, self.body.take().unwrap_or_default()));
        }
    }
}
