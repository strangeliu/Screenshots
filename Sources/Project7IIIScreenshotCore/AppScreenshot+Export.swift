//
//  AppScreenshot+Export.swift
//  Project7IIIScreenshots
//
//  Created by Shuhei Shitamori on 2025/04/25.
//

import Foundation

/// Concrete export API. Every member is explicitly `public` — unmarked members
/// of a package target become `package`, which Xcode test bundles cannot see.
public enum AppScreenshotRenderer: Sendable {
    /// Exports screenshots for the given `AppScreenshot` type.
    @MainActor
    public static func export<Content: AppScreenshot>(
        _ content: Content.Type,
        resourceBaseURL: URL? = nil,
        imageFormat: AppScreenshotImageFormat = .png,
        captureDelay: TimeInterval = 1.5
    ) async throws -> [AppScreenshotOutput] {
        var outputs: [AppScreenshotOutput] = []
        for environment in content.configuration.environments() {
            let renderingStrategy: RenderingStrategy
            if let resourceBaseURL {
                let imageData = try loadImageData(
                    device: environment.device,
                    resourceBaseURL: resourceBaseURL
                )
                renderingStrategy = .appleResource(imageData: imageData)
            } else {
                renderingStrategy = .virtual
            }

            let view = content.screenshotView(environment: environment)
                .environment(\.renderingStrategy, renderingStrategy)

            for index in 0..<environment.tileCount {
                let rect = environment.rect(for: index)
                let imageData = try await PNGDataConverter().convert(
                    view,
                    rect: rect,
                    imageFormat: imageFormat,
                    captureDelay: captureDelay
                )
                outputs.append(
                    AppScreenshotOutput(
                        imageData: imageData,
                        imageFormat: imageFormat,
                        environment: environment,
                        count: index
                    )
                )
            }
        }
        return outputs
    }

    private static func loadImageData(
        device: AppScreenshotDevice,
        resourceBaseURL: URL
    ) throws -> Data {
        do {
            return try BezelImageLoader().imageData(device, resourceBaseURL: resourceBaseURL)
        } catch {
            // On the simulator, the bundle may be partially accessible or the
            // cachesDirectory resolves to the simulator sandbox. Derive the host
            // Mac home from the bundle path as a fallback.
            let bundlePath = resourceBaseURL.path()
            if let range = bundlePath.range(of: "/Library/Developer/XCTestDevices/") {
                let hostHome = String(bundlePath[..<range.lowerBound])
                let hostCacheURL = URL(
                    filePath: hostHome
                ).appending(
                    path: "Library/Caches/com.nilsmango.Project7IIIScreenshots/AppleDesignResource/Bezels"
                )
                if hostCacheURL != resourceBaseURL,
                    FileManager.default.fileExists(atPath: hostCacheURL.path)
                {
                    return try BezelImageLoader().imageData(device, resourceBaseURL: hostCacheURL)
                }
            }
            throw error
        }
    }
}

public extension AppScreenshot {
    @MainActor
    public static func export(
        resourceBaseURL: URL? = nil,
        imageFormat: AppScreenshotImageFormat = .png,
        captureDelay: TimeInterval = 1.5
    ) async throws -> [AppScreenshotOutput] {
        try await AppScreenshotRenderer.export(
            Self.self,
            resourceBaseURL: resourceBaseURL,
            imageFormat: imageFormat,
            captureDelay: captureDelay
        )
    }
}

/// Represents a generated screenshot with its associated metadata.
///
/// This struct encapsulates the PNG image data of the screenshot along with
/// information about the environment in which it was generated, such as device type,
/// orientation, and localization settings.
public struct AppScreenshotOutput: Sendable {
    /// The raw image data of the screenshot.
    public let imageData: Data

    /// The image format used for rendering.
    public let imageFormat: AppScreenshotImageFormat

    /// The environment configuration used to generate the screenshot
    public let environment: AppScreenshotEnvironment

    /// The index of the screenshot in a series (when multiple screenshots are generated)
    public let count: Int

    /// Backward-compatible access to image data.
    public var pngData: Data { imageData }
}
