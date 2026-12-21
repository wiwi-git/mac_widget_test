//
//  PhotoLibrary.swift
//  PhotoFrameWidget
//
//  앱과 위젯이 App Group 폴더로 공유하는 사진 보관함.
//  사진은 Photos/<id>.jpg 로, 목록은 index.json 으로 저장한다.
//

import AppKit
import ImageIO
import UniformTypeIdentifiers
import os.log

enum AppConstants {
  static let appGroupID = "group.dev.duse.PhotoFrameWidget"
  static let widgetKind = "PhotoFrameWidget"
}

struct PhotoItem: Codable, Identifiable, Hashable {
  let id: UUID
  var name: String
  let fileName: String
  let addedAt: Date
}

enum PhotoLibraryError: Error {
  case unreadableImage
  case encodingFailed
}

/// 상태는 모두 불변(let)이고 변경은 파일 단위 원자적 쓰기라 여러 스레드에서 공유해도 된다.
final class PhotoLibrary: @unchecked Sendable {
  static let shared = PhotoLibrary()

  /// 위젯 프로세스 메모리 한도를 고려해 저장할 때 긴 쪽을 이 크기로 줄인다.
  static let maxPixelSize = 1024
  static let legacyImageKey = "widgetImageData"

  let directory: URL
  private let legacyDefaults: UserDefaults?
  private let fileManager = FileManager.default
  private let logger = Logger(subsystem: "dev.duse.PhotoFrameWidget", category: "PhotoLibrary")

  private var photosDirectory: URL { directory.appendingPathComponent("Photos", isDirectory: true) }
  private var indexURL: URL { directory.appendingPathComponent("index.json") }

  convenience init() {
    let container = FileManager.default
      .containerURL(forSecurityApplicationGroupIdentifier: AppConstants.appGroupID)
      ?? FileManager.default.temporaryDirectory.appendingPathComponent(AppConstants.appGroupID)
    self.init(directory: container.appendingPathComponent("PhotoLibrary", isDirectory: true),
              legacyDefaults: UserDefaults(suiteName: AppConstants.appGroupID))
  }

  init(directory: URL, legacyDefaults: UserDefaults?) {
    self.directory = directory
    self.legacyDefaults = legacyDefaults
  }

  // MARK: - 조회

  /// 최근에 추가한 순서.
  func items() -> [PhotoItem] {
    guard let data = try? Data(contentsOf: indexURL),
          let items = try? JSONDecoder().decode([PhotoItem].self, from: data) else { return [] }
    return items.sorted { $0.addedAt > $1.addedAt }
  }

  func item(id: UUID) -> PhotoItem? {
    items().first { $0.id == id }
  }

  func imageURL(for item: PhotoItem) -> URL {
    photosDirectory.appendingPathComponent(item.fileName)
  }

  func image(for id: UUID) -> NSImage? {
    guard let item = item(id: id) else { return nil }
    return NSImage(contentsOf: imageURL(for: item))
  }

  // MARK: - 변경

  @discardableResult
  func add(contentsOf url: URL) throws -> PhotoItem {
    let data = try Data(contentsOf: url)
    return try add(imageData: data, name: url.deletingPathExtension().lastPathComponent)
  }

  @discardableResult
  func add(imageData: Data, name: String, addedAt: Date = .now) throws -> PhotoItem {
    let jpeg = try Self.downscaledJPEG(from: imageData, maxPixelSize: Self.maxPixelSize)
    try fileManager.createDirectory(at: photosDirectory, withIntermediateDirectories: true)

    let id = UUID()
    let item = PhotoItem(id: id, name: name, fileName: "\(id.uuidString).jpg", addedAt: addedAt)
    try jpeg.write(to: imageURL(for: item), options: .atomic)

    var all = items()
    all.append(item)
    try save(all)
    logger.debug("사진 추가: \(name, privacy: .public)")
    return item
  }

  func rename(id: UUID, to name: String) throws {
    var all = items()
    guard let index = all.firstIndex(where: { $0.id == id }) else { return }
    all[index].name = name
    try save(all)
  }

  func remove(id: UUID) throws {
    var all = items()
    guard let index = all.firstIndex(where: { $0.id == id }) else { return }
    let removed = all.remove(at: index)
    try? fileManager.removeItem(at: imageURL(for: removed))
    try save(all)
  }

  /// 단일 이미지 시절(UserDefaults) 데이터를 보관함의 첫 사진으로 옮긴다.
  func migrateLegacyImageIfNeeded() {
    guard let data = legacyDefaults?.data(forKey: Self.legacyImageKey) else { return }
    do {
      try add(imageData: data, name: "기존 사진")
      legacyDefaults?.removeObject(forKey: Self.legacyImageKey)
      logger.debug("기존 단일 이미지를 보관함으로 옮김")
    } catch {
      logger.error("기존 이미지 이전 실패: \(error.localizedDescription, privacy: .public)")
    }
  }

  // MARK: - 내부

  private func save(_ items: [PhotoItem]) throws {
    try fileManager.createDirectory(at: directory, withIntermediateDirectories: true)
    try JSONEncoder().encode(items).write(to: indexURL, options: .atomic)
  }

  /// 방향 정보를 반영해 긴 쪽을 maxPixelSize 이하로 줄이고 JPEG로 인코딩.
  static func downscaledJPEG(from data: Data, maxPixelSize: Int) throws -> Data {
    guard let source = CGImageSourceCreateWithData(data as CFData, nil),
          CGImageSourceGetCount(source) > 0 else { throw PhotoLibraryError.unreadableImage }
    let options: [CFString: Any] = [
      kCGImageSourceCreateThumbnailFromImageAlways: true,
      kCGImageSourceCreateThumbnailWithTransform: true,
      kCGImageSourceThumbnailMaxPixelSize: maxPixelSize,
    ]
    guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
      throw PhotoLibraryError.unreadableImage
    }
    let output = NSMutableData()
    guard let dest = CGImageDestinationCreateWithData(output, UTType.jpeg.identifier as CFString, 1, nil) else {
      throw PhotoLibraryError.encodingFailed
    }
    CGImageDestinationAddImage(dest, cgImage, [kCGImageDestinationLossyCompressionQuality: 0.9] as CFDictionary)
    guard CGImageDestinationFinalize(dest) else { throw PhotoLibraryError.encodingFailed }
    return output as Data
  }
}
