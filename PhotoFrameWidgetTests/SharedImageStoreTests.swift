//
//  SharedImageStoreTests.swift
//  PhotoFrameWidgetTests
//
//  Shared/ 소스를 이 테스트 번들에 직접 컴파일해 호스트 앱 없이 검증한다.
//

import AppKit
import Testing

@Suite("SharedImageStore")
struct SharedImageStoreTests {
  /// 테스트마다 격리된 UserDefaults 도메인을 쓴다.
  private let suiteName = "dev.duse.PhotoFrameWidgetTests.\(UUID().uuidString)"

  private func makeStore() -> SharedImageStore {
    SharedImageStore(suiteName: suiteName)
  }

  private func cleanUp() {
    UserDefaults(suiteName: suiteName)?.removePersistentDomain(forName: suiteName)
  }

  private func makeImage(width: Int = 4, height: Int = 3, color: NSColor = .red) -> NSImage {
    let image = NSImage(size: NSSize(width: width, height: height))
    image.lockFocus()
    color.setFill()
    NSRect(x: 0, y: 0, width: width, height: height).fill()
    image.unlockFocus()
    return image
  }

  @Test("저장된 이미지가 없으면 nil")
  func loadWithoutSavedImageReturnsNil() {
    defer { cleanUp() }
    #expect(makeStore().loadImage() == nil)
  }

  @Test("저장한 이미지를 같은 크기로 다시 불러온다")
  func saveThenLoadRoundTrips() throws {
    defer { cleanUp() }
    let store = makeStore()

    #expect(store.save(makeImage(width: 4, height: 3)))

    let loaded = try #require(store.loadImage())
    #expect(loaded.size == NSSize(width: 4, height: 3))
  }

  @Test("다시 저장하면 마지막 이미지로 덮어쓴다")
  func saveOverwritesPreviousImage() throws {
    defer { cleanUp() }
    let store = makeStore()

    store.save(makeImage(width: 4, height: 3))
    store.save(makeImage(width: 8, height: 2))

    let loaded = try #require(store.loadImage())
    #expect(loaded.size == NSSize(width: 8, height: 2))
  }

  @Test("같은 suite를 쓰는 다른 인스턴스(앱↔위젯)에서도 보인다")
  func imageIsSharedAcrossInstances() {
    defer { cleanUp() }

    makeStore().save(makeImage())

    #expect(makeStore().loadImage() != nil)
  }

  @Test("이미지가 아닌 데이터가 저장돼 있으면 nil")
  func corruptDataReturnsNil() {
    defer { cleanUp() }
    UserDefaults(suiteName: suiteName)?.set(Data("not an image".utf8), forKey: "widgetImageData")

    #expect(makeStore().loadImage() == nil)
  }

  @Test("빈 이미지는 저장에 실패한다")
  func savingEmptyImageFails() {
    defer { cleanUp() }
    let store = makeStore()

    #expect(store.save(NSImage()) == false)
    #expect(store.loadImage() == nil)
  }
}
