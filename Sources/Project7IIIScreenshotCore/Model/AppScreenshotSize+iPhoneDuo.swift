//
//  AppScreenshotSize+iPhoneDuo.swift
//  Project7IIIScreenshots
//

import Foundation

extension AppScreenshotSize {

    /// An iPhone Duo screenshot.
    ///
    /// Inner display is 2007×2853 (portrait) or 2853×2007 (landscape).
    /// Outer display is 1398×2034 or 2034×1398. `outerOpen` is the exterior
    /// of the unfolded phone; its screen is the outer display in portrait.
    public static func iPhoneDuo(_ model: IPhoneDuoModel = .inner()) -> AppScreenshotSize {
        AppScreenshotSize(device: model.device, size: model.size)
    }

    public struct IPhoneDuoModel {
        let device: AppScreenshotDevice
        let size: AppScreenshotSizeOption

        public enum Finish: CaseIterable {
            case nightSky
            case starWhite
        }

        enum AppScreenshotSizeOption: SizeOption {
            case innerPortrait
            case innerLandscape
            case outerPortrait
            case outerLandscape

            var size: CGSize {
                switch self {
                case .innerPortrait: CGSize(width: 2007, height: 2853)
                case .innerLandscape: CGSize(width: 2853, height: 2007)
                case .outerPortrait: CGSize(width: 1398, height: 2034)
                case .outerLandscape: CGSize(width: 2034, height: 1398)
                }
            }
        }

        public static func inner(
            color: Finish = .nightSky,
            orientation: DeviceOrientation = .portrait
        ) -> IPhoneDuoModel {
            Self(
                device: AppScreenshotDevice(
                    orientation: orientation,
                    color: color.deviceColor,
                    model: .iPhoneDuoInner
                ),
                size: orientation == .portrait ? .innerPortrait : .innerLandscape
            )
        }

        public static func outer(
            color: Finish = .nightSky,
            orientation: DeviceOrientation = .portrait
        ) -> IPhoneDuoModel {
            Self(
                device: AppScreenshotDevice(
                    orientation: orientation,
                    color: color.deviceColor,
                    model: .iPhoneDuoOuter
                ),
                size: orientation == .portrait ? .outerPortrait : .outerLandscape
            )
        }

        /// Unfolded phone seen from the outside. The cutout is the outer display, portrait.
        public static func outerOpen(color: Finish = .nightSky) -> IPhoneDuoModel {
            Self(
                device: AppScreenshotDevice(
                    orientation: .portrait,
                    color: color.deviceColor,
                    model: .iPhoneDuoOuterOpen
                ),
                size: .outerPortrait
            )
        }
    }

    static var iPhoneDuoAll: [AppScreenshotSize] {
        IPhoneDuoModel.Finish.allCases.flatMap { color in
            DeviceOrientation.allCases.flatMap { orientation in
                [
                    iPhoneDuo(.inner(color: color, orientation: orientation)),
                    iPhoneDuo(.outer(color: color, orientation: orientation)),
                ]
            } + [iPhoneDuo(.outerOpen(color: color))]
        }
    }
}

extension AppScreenshotSize.IPhoneDuoModel.Finish: DeviceColorConvertable {
    var deviceColor: DeviceColor {
        switch self {
        case .nightSky: .nightSky
        case .starWhite: .starWhite
        }
    }
}
