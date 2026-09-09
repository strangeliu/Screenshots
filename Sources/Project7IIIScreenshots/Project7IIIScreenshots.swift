import Foundation
@_exported import Project7IIIScreenshotCore

/// Public export entry point in this module so TestTools does not call a
/// protocol-extension method that Swift may compile as `package`.
@MainActor
public func exportAppScreenshot<Content: AppScreenshot>(
    _ content: Content.Type,
    resourceBaseURL: URL? = nil,
    imageFormat: AppScreenshotImageFormat = .png,
    captureDelay: TimeInterval = 1.5
) async throws -> [AppScreenshotOutput] {
    try await AppScreenshotRenderer.export(
        content,
        resourceBaseURL: resourceBaseURL,
        imageFormat: imageFormat,
        captureDelay: captureDelay
    )
}
