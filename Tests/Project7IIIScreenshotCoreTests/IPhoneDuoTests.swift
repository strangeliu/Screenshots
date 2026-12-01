import Foundation
import Testing

@testable import Project7IIIScreenshotCore

struct IPhoneDuoTests {
    @Test(arguments: [
        (
            AppScreenshotSize.iPhoneDuo(.inner()), DeviceModel.iPhoneDuoInner, DeviceColor.nightSky,
            CGRect(x: 120, y: 120, width: 2007, height: 2853), CGSize(width: 2247, height: 3093),
            CGSize(width: 669, height: 951)
        ),
        (
            .iPhoneDuo(.inner(color: .starWhite, orientation: .landscape)), .iPhoneDuoInner, .starWhite,
            CGRect(x: 120, y: 120, width: 2853, height: 2007), CGSize(width: 3093, height: 2247),
            CGSize(width: 951, height: 669)
        ),
        (
            .iPhoneDuo(.outer()), .iPhoneDuoOuter, .nightSky,
            CGRect(x: 88, y: 80, width: 1398, height: 2034), CGSize(width: 1574, height: 2194),
            CGSize(width: 466, height: 678)
        ),
        (
            .iPhoneDuo(.outer(orientation: .landscape)), .iPhoneDuoOuter, .nightSky,
            CGRect(x: 80, y: 88, width: 2034, height: 1398), CGSize(width: 2194, height: 1574),
            CGSize(width: 678, height: 466)
        ),
        (
            .iPhoneDuo(.outerOpen(color: .starWhite)), .iPhoneDuoOuterOpen, .starWhite,
            CGRect(x: 1570, y: 80, width: 1398, height: 2034), CGSize(width: 3056, height: 2194),
            CGSize(width: 466, height: 678)
        ),
    ])
    func screenCutoutMatchesTheBezel(
        size: AppScreenshotSize,
        model: DeviceModel,
        color: DeviceColor,
        screen: CGRect,
        image: CGSize,
        points: CGSize
    ) {
        let device = size.device
        #expect(device.model == model)
        #expect(device.color == color)
        #expect(size.size.size == screen.size)
        #expect(device.screenSize == points)
        #expect(device.appldeBezelDefinition.screenRect == screen)
        #expect(device.appldeBezelDefinition.imageSize == image)
        #expect(device.dynamicIdsand == nil)
        #expect(device.model.screenshotDirectoryName.hasPrefix("iPhone_Duo_"))
    }

    @Test
    func loaderUsesApplesPoseFileName() throws {
        let root = FileManager.default.temporaryDirectory.appending(
            path: "IPhoneDuoBezel-\(UUID().uuidString)"
        )
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let fileName = "iPhone Duo - Night Sky - Inner Open Landscape.png"
        try Data([0x89, 0x50, 0x4E, 0x47]).write(to: root.appending(path: fileName))

        let data = try BezelImageLoader().imageData(
            AppScreenshotSize.iPhoneDuo(.inner(orientation: .landscape)).device,
            resourceBaseURL: root
        )
        #expect(data.count == 4)
    }
}
