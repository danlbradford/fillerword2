import CoreGraphics
import Foundation
import ImageIO
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class ExportService {
    private let fileManager: FileManager

    init(fileManager: FileManager = .default) {
        self.fileManager = fileManager
    }

    func shareCardURL(for summary: SessionSummary) throws -> URL {
        guard let image = renderShareCard(summary: summary) else {
            throw ExportError.renderFailed
        }
        let url = makeTemporaryURL(prefix: "ShareCard", summary: summary, fileExtension: "png")
        try writePNG(image: image, to: url)
        return url
    }

    func pdfReportURL(for summary: SessionSummary) throws -> URL {
        guard let image = renderShareCard(summary: summary) else {
            throw ExportError.renderFailed
        }
        let url = makeTemporaryURL(prefix: "Report", summary: summary, fileExtension: "pdf")
        try writePDF(image: image, to: url)
        return url
    }

    private func renderShareCard(summary: SessionSummary) -> CGImage? {
        let view = ShareCardView(summary: summary)
        let renderer = ImageRenderer(content: view)
        renderer.proposedSize = .init(width: 1200, height: 630)
        renderer.scale = 2
        return renderer.cgImage
    }

    private func writePNG(image: CGImage, to url: URL) throws {
        guard let destination = CGImageDestinationCreateWithURL(
            url as CFURL,
            UTType.png.identifier as CFString,
            1,
            nil
        ) else {
            throw ExportError.fileWriteFailed
        }
        CGImageDestinationAddImage(destination, image, nil)
        if !CGImageDestinationFinalize(destination) {
            throw ExportError.fileWriteFailed
        }
    }

    private func writePDF(image: CGImage, to url: URL) throws {
        var mediaBox = CGRect(x: 0, y: 0, width: 612, height: 792)
        guard let context = CGContext(url as CFURL, mediaBox: &mediaBox, nil) else {
            throw ExportError.fileWriteFailed
        }
        context.beginPDFPage(nil)
        context.draw(image, in: mediaBox.insetBy(dx: 48, dy: 48))
        context.endPDFPage()
        context.closePDF()
    }

    private func makeTemporaryURL(prefix: String, summary: SessionSummary, fileExtension: String) -> URL {
        let dateString = dateStamp(summary.sessionDate)
        let name = sanitizeFileComponent(summary.sessionName)
        let filename = "FillerWordCounter_\(dateString)_\(name).\(fileExtension)"
        return fileManager.temporaryDirectory.appending(path: filename)
    }

    private func dateStamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    private func sanitizeFileComponent(_ value: String?) -> String {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "Session"
        var output = ""
        output.reserveCapacity(trimmed.count)

        var previousHyphen = false
        for character in trimmed {
            if character.isLetter || character.isNumber {
                output.append(character)
                previousHyphen = false
            } else if character == " " || character == "-" || character == "_" {
                if !previousHyphen {
                    output.append("-")
                    previousHyphen = true
                }
            }
        }

        if output.isEmpty {
            return "Session"
        }
        return output
    }
}
