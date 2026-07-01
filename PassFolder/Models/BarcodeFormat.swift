import Vision

enum BarcodeFormat: String, CaseIterable, Codable, Identifiable {
    case qr
    case aztec
    case code128
    case pdf417
    case ean13
    case ean8
    case upce
    case code39
    case code93
    case dataMatrix
    case itf14
    case codabar
    case unknown

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .qr: "QR Code"
        case .aztec: "Aztec"
        case .code128: "Code 128"
        case .pdf417: "PDF417"
        case .ean13: "EAN-13"
        case .ean8: "EAN-8"
        case .upce: "UPC-E"
        case .code39: "Code 39"
        case .code93: "Code 93"
        case .dataMatrix: "Data Matrix"
        case .itf14: "ITF-14"
        case .codabar: "Codabar"
        case .unknown: "Unknown"
        }
    }

    init(symbology: VNBarcodeSymbology) {
        switch symbology {
        case .qr:
            self = .qr
        case .aztec:
            self = .aztec
        case .code128:
            self = .code128
        case .pdf417:
            self = .pdf417
        case .ean13:
            self = .ean13
        case .ean8:
            self = .ean8
        case .upce:
            self = .upce
        case .code39, .code39Checksum, .code39FullASCII, .code39FullASCIIChecksum:
            self = .code39
        case .code93, .code93i:
            self = .code93
        case .dataMatrix:
            self = .dataMatrix
        case .itf14, .i2of5, .i2of5Checksum:
            self = .itf14
        case .codabar:
            self = .codabar
        default:
            self = .unknown
        }
    }
}
