# Pass Folder

Pass Folder is a native iOS app for digitizing and organizing paper tickets, attraction tickets, museum tickets, boarding-like paper credentials, and screenshots. It imports or scans a ticket image, extracts local text and barcode data, lets the user review and edit the details, and stores a polished digital pass inside the app.

The app is a personal ticket organizer. It does not create fake tickets, does not alter the original ticket image, and does not guarantee that a generated pass will be accepted by a venue, airline, attraction, museum, or ticketing provider.

## Milestone 1 Status

Milestone 1 is a working non-AI MVP.

Implemented:

- Native iOS 17+ SwiftUI app.
- SwiftData persistence for saved tickets.
- Home screen with a responsive ticket grid.
- Add Ticket flow using PhotosUI image import.
- Local Vision OCR for text extraction.
- Local Vision barcode and QR detection.
- Extraction Review screen with:
  - original image preview
  - OCR text
  - OCR confidence
  - detected barcode payload
  - detected barcode format
  - warnings for low-confidence or missing extraction data
  - editable title, venue, location, visit date, end date, ticket type, and theme
- Local storage of the original ticket image.
- Ticket detail screen with a native SwiftUI pass preview card.
- Settings screen with placeholders for:
  - user-provided OpenAI API key, stored in Keychain
  - pass signing server URL
- Disabled Apple Wallet export button with explanatory text.

Intentionally not implemented yet:

- AI extraction refinement.
- Pass signing.
- `.pkpass` generation.
- Apple Wallet export.

## Product Boundary

Pass Folder always preserves the original scanned or imported ticket image. Extracted data is treated as user-reviewable metadata, not as proof of ticket validity.

Before any future Wallet export, the user must confirm the extracted fields. Wallet export will require a trusted pass signing server. Apple Wallet certificates, private keys, and pass signing logic must never be embedded in the iOS app.

## Requirements

- Xcode 26 or newer recommended.
- iOS 17+ deployment target.
- SwiftUI.
- SwiftData.
- Vision / VisionKit.
- PhotosUI.
- PassKit for presenting already-generated passes only.

## Building

Open the project in Xcode:

```sh
open "PassFolder.xcodeproj"
```

Or run a simulator compile check from the command line:

```sh
xcodebuild \
  -project "PassFolder.xcodeproj" \
  -scheme "Pass Folder" \
  -destination "platform=iOS Simulator,name=iPhone 17" \
  CODE_SIGNING_ALLOWED=NO \
  build
```

## Project Structure

```text
PassFolder/
  Models/
    PassTicket.swift
    TicketExtractionResult.swift
    PassTheme.swift
    BarcodeFormat.swift
    WalletStatus.swift

  Services/
    ScanService.swift
    OCRService.swift
    BarcodeDetectionService.swift
    OpenAIService.swift
    KeychainService.swift
    PassSigningClient.swift
    WalletService.swift
    ImageStorageService.swift

  Views/
    AppView.swift
    TicketListView.swift
    TicketDetailView.swift
    AddTicketFlowView.swift
    ScannerView.swift
    ExtractionReviewView.swift
    TicketEditorView.swift
    PassPreviewCard.swift
    TemplatePickerView.swift
    SettingsView.swift
```

## Architecture Notes

- `PassTicket` is the SwiftData model for saved tickets.
- `ImageStorageService` stores imported originals outside the database and keeps filenames on the model.
- `OCRService` runs local Vision text recognition.
- `BarcodeDetectionService` runs local Vision barcode detection.
- `OpenAIService` is a placeholder for a future opt-in AI refinement milestone.
- `KeychainService` stores the user-provided OpenAI API key.
- `PassSigningClient` is a placeholder for calling a future signing server.
- `WalletService` is limited to presenting already-signed pass data.

## Privacy And Safety

- No OpenAI API key is hardcoded.
- OpenAI is not called in Milestone 1.
- Ticket extraction runs locally on device.
- Original ticket images are preserved.
- The app shows warnings when OCR text or barcode detection is missing or uncertain.
- Wallet export is disabled until a signing server exists.

## Next Milestone Recommendation

Add a pass signing server contract and export pipeline:

- Define the request/response format for server-side `.pkpass` signing.
- Add validation before export.
- Generate a pass preview summary before signing.
- Require user confirmation before requesting a signed pass.
- Present the signed `.pkpass` through PassKit only after the server returns valid pass data.
