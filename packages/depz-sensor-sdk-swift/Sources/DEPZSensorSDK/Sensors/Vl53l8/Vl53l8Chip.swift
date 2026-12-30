import Foundation

/// What differs between the sensors of the family: their firmware, and the bus the board has them on.
enum Vl53l8Chip: String {
    case l8cx = "cx", l8ch = "ch", l7cx, l7ch

    /// VL53L5 and VL53L7: on I2C, with another boot sequence.
    var onI2c: Bool { self == .l7cx || self == .l7ch }
    var maxRead: Int { onI2c ? 1536 : 2048 }
    /// The largest piece of a frame the board sends.
    var maxChunk: Int { onI2c ? 1536 : 1528 }
    /// Slower than this a VL53L8 never starts.
    var minFrequencyHz: Int { onI2c ? 1 : 2 }
    var hasDeepSleep: Bool { self != .l7cx }
    var hasAutoStop: Bool { self != .l7cx }
    /// What the sensor says of a firmware that arrived whole; nil: it does not tell.
    var firmwareChecksum: Int? {
        switch self {
        case .l8cx: return 0xCADF_7CAF
        case .l8ch, .l7ch: return 0x0C0B_6C9E
        case .l7cx: return nil
        }
    }
    var footerOffset: Int { self == .l8cx ? 12 : 4 }
    var frameTail: Int { self == .l8cx ? 32 : 24 }
    var outputEnables3: Int { self == .l8cx || self == .l7cx ? 0xC000_0000 : 0 }

    func isOwn(device: Int, revision: Int) -> Bool {
        onI2c ? revision == 0x02 || (device == 0xF0 && revision == 0x01) : device == 0xF0 && revision == 0x0C
    }

    // MARK: ST's data (see LICENSE-BSD-3-Clause.txt)

    static let firmwareSize = 0x15000
    static let xtalkSize = 776

    func firmware() throws -> [UInt8] { try Self.load(self == .l7ch ? "ch" : rawValue, "firmware", Self.firmwareSize) }
    func defaultConfiguration() throws -> [UInt8] { try Self.load(rawValue, "default_configuration", 972) }
    static func defaultXtalk() throws -> [UInt8] { try load("cx", "default_xtalk", xtalkSize) }
    static func getNvmCommand() throws -> [UInt8] { try load("cx", "get_nvm_cmd", 40) }

    private static func load(_ set: String, _ name: String, _ size: Int) throws -> [UInt8] {
        guard let url = Bundle.module.url(forResource: name, withExtension: "bin", subdirectory: "vl53l8/" + set),
            let data = try? Data(contentsOf: url), data.count == size
        else { throw DepzError.io("the package's resource vl53l8/\(set)/\(name).bin is missing or damaged") }
        return [UInt8](data)
    }

    /// Reads the crosstalk calibration back.
    static let getXtalkCommand = [UInt8](
        hex: """
        540000409fd800c09fe401409ff800409ffc0404a0fc0100a10c0100a11c00c0a1280902a2480040a24c0081a2540081a25c0081a2640081\
        a26c0084a28c00820000000f07020044
        """)!

    /// The command that calibrates the crosstalk: each firmware takes only its own.
    var calibrateXtalkCommand: [UInt8] {
        let t = Self.calibrateXtalk
        switch self {
        case .l8ch, .l7ch: return t
        case .l8cx:
            var t = t
            t.insert(contentsOf: [UInt8](repeating: 0, count: 12), at: 620)
            t.insert(contentsOf: [UInt8](repeating: 0, count: 4), at: 588)
            return t
        case .l7cx:
            var t = t
            (t[693], t[697]) = (1, 0)
            return t
        }
    }

    private static let calibrateXtalk = [UInt8](
        hex: """
        545000800004080800000404ad3000800301060300000100ad38010001e0014000100010010001000000000154580040041a0200545c0140\
        0001005100000fa00fa003e802801f400000050054700080032003200000000854780100011b002100330000020000010401080254880140\
        0000000000000000000000000000000000000800ad48010001f40000030600100808080800000008ad6001000000008000000000201f01f4\
        00001d0aad70008008001f4000000001ad78008000a0032000010190ad80004000002800ad8400800000320003200000ad8c00800258ff38\
        0000000cad94010000019000fffffc000000040000000100ada400c00480061a0080058000000106adb000c00480061a1900058000000190\
        adbc044000000000000000000012002500000006000000050000000500000006000000040000000f0000005a00000000000000090b0c0b0b\
        030311050101010100000000000d0000ae00010400000004000000080000000a0000000c0000000d0000000e000000080000000800000010\
        000000100000002000000020000000060000050a02000c0800000000ae400040000000ffae44004000100401ae48004000001000ae4c0040\
        00000001ae500140000000140400280003206c000000000000000000ae64004000000001aed8010000c805dc00000ccd0104000000012601\
        b5500282a3e8a3b8a438a428a648a448a788a748ac10a79099bc99b49afc9abc000000000000000000000000000000000000000000000000\
        00000000000000000000000000000000000000000000000000000000b5a00282008803000082008204040408008004010902090804040080\
        0401040100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000\
        b5f0004000040000b39c01004000051e021b087c8000120100010800b6c000c0000060000000200000000000aea8004000000405aeac0080\
        0100010000020000aeb4004000000000aeb800810000000000000000aec000810000000000000000aec800810801010800000008aed00081\
        0108080800000001b5f400800000000000000000b5fc00800000000000000000b604004000000000b6080044000000000000000000000000\
        00000000b618004400000000000000000000000000000000b628004400000000000000000000000000000000b63800440000000000000000\
        0000000000000000b648010000000000000000000000000000000000b658010000000000000000000000000000000000b668010000000000\
        0000000000000000000000005470008000000000000000020000000f000103d4
        """)!
}
