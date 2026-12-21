//
//  PhotoLibraryTests.swift
//  PhotoFrameWidgetTests
//
//  Shared/ 소스를 이 테스트 번들에 직접 컴파일해 호스트 앱 없이 검증한다.
//

import AppKit
import Testing

/// 테스트마다 격리된 임시 폴더와 UserDefaults 도메인.
final class LibraryFixture {
  let directory = FileManager.default.temporaryDirectory
    .appendingPathComponent("PhotoLibraryTests-\(UUID().uuidString)", isDirectory: true)
  let suiteName = "dev.duse.PhotoFrameWidgetTests.\(UUID().uuidString)"
  lazy var defaults = UserDefaults(suiteName: suiteName)!
  lazy var library = PhotoLibrary(directory: directory, legacyDefaults: defaults)

  deinit {
    try? FileManager.default.removeItem(at: directory)
    UserDefaults(suiteName: suiteName)?.removePersistentDomain(forName: suiteName)
  }
}

func makePNG(width: Int, height: Int, color: NSColor = .red) -> Data {
  let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height,
                             bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                             colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  color.setFill()
  NSRect(x: 0, y: 0, width: width, height: height).fill()
  NSGraphicsContext.restoreGraphicsState()
  return rep.representation(using: .png, properties: [:])!
}

func pixelSize(of url: URL) -> (Int, Int)? {
  guard let rep = NSImageRep(contentsOf: url) else { return nil }
  return (rep.pixelsWide, rep.pixelsHigh)
}

@Suite("PhotoLibrary")
struct PhotoLibraryTests {
  let fixture = LibraryFixture()
  var library: PhotoLibrary { fixture.library }

  @Test("처음에는 비어 있다")
  func startsEmpty() {
    #expect(library.items().isEmpty)
  }

  @Test("사진을 추가하면 목록과 파일이 생긴다")
  func addCreatesItemAndFile() throws {
    let item = try library.add(imageData: makePNG(width: 20, height: 10), name: "바다")

    #expect(library.items() == [item])
    #expect(FileManager.default.fileExists(atPath: library.imageURL(for: item).path))
    #expect(library.image(for: item.id) != nil)
  }

  @Test("목록은 최근에 추가한 순서")
  func itemsAreNewestFirst() throws {
    let old = try library.add(imageData: makePNG(width: 4, height: 4), name: "old", addedAt: .distantPast)
    let new = try library.add(imageData: makePNG(width: 4, height: 4), name: "new", addedAt: .now)

    #expect(library.items().map(\.id) == [new.id, old.id])
  }

  @Test("큰 이미지는 긴 쪽이 maxPixelSize가 되도록 줄인다")
  func largeImagesAreDownscaled() throws {
    let item = try library.add(imageData: makePNG(width: 3000, height: 1500), name: "큰 사진")

    let size = try #require(pixelSize(of: library.imageURL(for: item)))
    #expect(size.0 == PhotoLibrary.maxPixelSize)
    #expect(size.1 == PhotoLibrary.maxPixelSize / 2)
  }

  @Test("작은 이미지는 키우지 않는다")
  func smallImagesKeepSize() throws {
    let item = try library.add(imageData: makePNG(width: 300, height: 200), name: "작은 사진")

    let size = try #require(pixelSize(of: library.imageURL(for: item)))
    #expect(size.0 == 300 && size.1 == 200)
  }

  @Test("이미지가 아닌 데이터는 추가에 실패하고 목록이 그대로다")
  func invalidDataThrows() {
    #expect(throws: PhotoLibraryError.self) {
      try library.add(imageData: Data("not an image".utf8), name: "x")
    }
    #expect(library.items().isEmpty)
  }

  @Test("이름을 바꾼다")
  func renameUpdatesName() throws {
    let item = try library.add(imageData: makePNG(width: 4, height: 4), name: "before")
    try library.rename(id: item.id, to: "after")

    #expect(library.item(id: item.id)?.name == "after")
  }

  @Test("삭제하면 목록과 파일이 모두 사라진다")
  func removeDeletesItemAndFile() throws {
    let item = try library.add(imageData: makePNG(width: 4, height: 4), name: "삭제")
    let url = library.imageURL(for: item)
    try library.remove(id: item.id)

    #expect(library.items().isEmpty)
    #expect(!FileManager.default.fileExists(atPath: url.path))
  }

  @Test("같은 폴더를 쓰는 다른 인스턴스(앱↔위젯)에서도 보인다")
  func sharedAcrossInstances() throws {
    let item = try library.add(imageData: makePNG(width: 4, height: 4), name: "공유")
    let other = PhotoLibrary(directory: fixture.directory, legacyDefaults: nil)

    #expect(other.items() == [item])
  }

  @Test("기존 단일 이미지를 보관함으로 옮기고 원본 키를 지운다")
  func migratesLegacyImage() {
    fixture.defaults.set(makePNG(width: 8, height: 8), forKey: PhotoLibrary.legacyImageKey)

    library.migrateLegacyImageIfNeeded()

    #expect(library.items().map(\.name) == ["기존 사진"])
    #expect(fixture.defaults.data(forKey: PhotoLibrary.legacyImageKey) == nil)
  }

  @Test("옮길 기존 이미지가 없으면 아무것도 하지 않는다 (여러 번 호출해도 안전)")
  func migrationIsIdempotent() {
    fixture.defaults.set(makePNG(width: 8, height: 8), forKey: PhotoLibrary.legacyImageKey)
    library.migrateLegacyImageIfNeeded()
    library.migrateLegacyImageIfNeeded()

    #expect(library.items().count == 1)
  }
}

@Suite("WidgetPhotoResolver")
struct WidgetPhotoResolverTests {
  let fixture = LibraryFixture()
  var library: PhotoLibrary { fixture.library }

  @Test("보관함이 비어 있으면 emptyLibrary")
  func emptyLibrary() {
    guard case .emptyLibrary = WidgetPhotoResolver.resolve(selectedID: nil, library: library) else {
      Issue.record("emptyLibrary여야 함"); return
    }
  }

  @Test("선택하지 않았으면 가장 최근 사진")
  func defaultsToLatest() throws {
    try library.add(imageData: makePNG(width: 4, height: 4), name: "old", addedAt: .distantPast)
    try library.add(imageData: makePNG(width: 6, height: 2), name: "new", addedAt: .now)

    guard case .photo(let image) = WidgetPhotoResolver.resolve(selectedID: nil, library: library) else {
      Issue.record("photo여야 함"); return
    }
    #expect(image.size == NSSize(width: 6, height: 2))
  }

  @Test("선택한 사진을 보여준다 (최근 사진이 아니어도)")
  func usesSelection() throws {
    let old = try library.add(imageData: makePNG(width: 4, height: 4), name: "old", addedAt: .distantPast)
    try library.add(imageData: makePNG(width: 6, height: 2), name: "new", addedAt: .now)

    guard case .photo(let image) = WidgetPhotoResolver.resolve(selectedID: old.id, library: library) else {
      Issue.record("photo여야 함"); return
    }
    #expect(image.size == NSSize(width: 4, height: 4))
  }

  @Test("선택한 사진이 삭제됐으면 missingSelection")
  func missingSelection() throws {
    let item = try library.add(imageData: makePNG(width: 4, height: 4), name: "x")
    try library.remove(id: item.id)

    guard case .missingSelection = WidgetPhotoResolver.resolve(selectedID: item.id, library: library) else {
      Issue.record("missingSelection이어야 함"); return
    }
  }
}

@Suite("PhotoQuery")
struct PhotoQueryTests {
  let fixture = LibraryFixture()

  @Test("추천 목록은 보관함 전체, 최근 순")
  func suggestedEntities() async throws {
    let old = try fixture.library.add(imageData: makePNG(width: 4, height: 4), name: "old", addedAt: .distantPast)
    let new = try fixture.library.add(imageData: makePNG(width: 4, height: 4), name: "new", addedAt: .now)

    let entities = try await PhotoQuery(library: fixture.library).suggestedEntities()
    #expect(entities.map(\.id) == [new.id, old.id])
    #expect(entities.map(\.name) == ["new", "old"])
  }

  @Test("id로 찾을 때 없는 id는 빠진다")
  func entitiesForIdentifiers() async throws {
    let item = try fixture.library.add(imageData: makePNG(width: 4, height: 4), name: "a")

    let entities = try await PhotoQuery(library: fixture.library).entities(for: [item.id, UUID()])
    #expect(entities.map(\.id) == [item.id])
  }
}
