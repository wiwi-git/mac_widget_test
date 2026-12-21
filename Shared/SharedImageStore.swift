//
//  SharedImageStore.swift
//  PhotoFrameWidget
//
//  앱과 위젯 익스텐션이 App Group UserDefaults로 이미지를 주고받는 저장소.
//

import AppKit
import os.log

enum AppConstants {
  static let appGroupID = "group.dev.duse.PhotoFrameWidget"
  static let widgetKind = "PhotoFrameWidget"
}

struct SharedImageStore {
  static let shared = SharedImageStore()

  private static let imageDataKey = "widgetImageData"
  private let logger = Logger(subsystem: "dev.duse.PhotoFrameWidget", category: "SharedImageStore")
  private let defaults: UserDefaults?

  init(suiteName: String = AppConstants.appGroupID) {
    defaults = UserDefaults(suiteName: suiteName)
  }

  /// 저장된 이미지. 없거나 디코딩 실패 시 nil.
  func loadImage() -> NSImage? {
    guard let data = defaults?.data(forKey: Self.imageDataKey) else {
      logger.debug("저장된 이미지 데이터 없음")
      return nil
    }
    guard let image = NSImage(data: data) else {
      logger.error("이미지 디코딩 실패 (\(data.count) bytes)")
      return nil
    }
    return image
  }

  /// 이미지를 PNG로 변환해 저장. 성공 여부 반환.
  @discardableResult
  func save(_ image: NSImage) -> Bool {
    guard let tiff = image.tiffRepresentation,
          let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else {
      logger.error("PNG 변환 실패")
      return false
    }
    defaults?.set(png, forKey: Self.imageDataKey)
    logger.debug("이미지 저장 완료 (\(png.count) bytes)")
    return true
  }
}
