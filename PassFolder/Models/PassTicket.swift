import Foundation
import SwiftData

@Model
final class PassTicket: Identifiable {
    @Attribute(.unique) var id: UUID
    var title: String
    var venueName: String
    var locationName: String
    var visitDate: Date
    var endDate: Date?
    var ticketType: String?
    var barcodePayload: String?
    var barcodeFormatRawValue: String?
    var originalImageFilename: String
    var artworkImageFilename: String?
    var themeRawValue: String
    var walletStatusRawValue: String
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        venueName: String,
        locationName: String,
        visitDate: Date,
        endDate: Date? = nil,
        ticketType: String? = nil,
        barcodePayload: String? = nil,
        barcodeFormat: BarcodeFormat? = nil,
        originalImageFilename: String,
        artworkImageFilename: String? = nil,
        theme: PassTheme = .ocean,
        walletStatus: WalletStatus = .requiresSigningServer,
        createdAt: Date = .now,
        updatedAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.venueName = venueName
        self.locationName = locationName
        self.visitDate = visitDate
        self.endDate = endDate
        self.ticketType = ticketType
        self.barcodePayload = barcodePayload
        self.barcodeFormatRawValue = barcodeFormat?.rawValue
        self.originalImageFilename = originalImageFilename
        self.artworkImageFilename = artworkImageFilename
        self.themeRawValue = theme.rawValue
        self.walletStatusRawValue = walletStatus.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    var barcodeFormat: BarcodeFormat? {
        get {
            guard let barcodeFormatRawValue else { return nil }
            return BarcodeFormat(rawValue: barcodeFormatRawValue) ?? .unknown
        }
        set {
            barcodeFormatRawValue = newValue?.rawValue
            updatedAt = .now
        }
    }

    var theme: PassTheme {
        get { PassTheme(rawValue: themeRawValue) ?? .ocean }
        set {
            themeRawValue = newValue.rawValue
            updatedAt = .now
        }
    }

    var walletStatus: WalletStatus {
        get { WalletStatus(rawValue: walletStatusRawValue) ?? .requiresSigningServer }
        set {
            walletStatusRawValue = newValue.rawValue
            updatedAt = .now
        }
    }
}
