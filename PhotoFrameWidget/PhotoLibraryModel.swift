//
//  PhotoLibraryModel.swift
//  PhotoFrameWidget
//
//  앱 화면용 보관함 상태. 변경할 때마다 위젯을 다시 그린다.
//

import AppKit
import Observation
import WidgetKit

@MainActor
@Observable
final class PhotoLibraryModel {
  private(set) var items: [PhotoItem] = []
  private(set) var thumbnails: [UUID: NSImage] = [:]
  var errorMessage: String?

  private let library: PhotoLibrary

  init(library: PhotoLibrary = .shared) {
    self.library = library
    library.migrateLegacyImageIfNeeded()
    reload()
  }

  func reload() {
    items = library.items()
    thumbnails = Dictionary(uniqueKeysWithValues: items.compactMap { item in
      NSImage(contentsOf: library.imageURL(for: item)).map { (item.id, $0) }
    })
  }

  func add(urls: [URL]) {
    var failed: [String] = []
    for url in urls {
      let accessing = url.startAccessingSecurityScopedResource()
      defer { if accessing { url.stopAccessingSecurityScopedResource() } }
      do {
        try library.add(contentsOf: url)
      } catch {
        failed.append(url.lastPathComponent)
      }
    }
    if !failed.isEmpty {
      errorMessage = "추가하지 못한 파일: \(failed.joined(separator: ", "))"
    }
    didChange()
  }

  func rename(_ item: PhotoItem, to name: String) {
    let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty else { return }
    perform { try library.rename(id: item.id, to: trimmed) }
  }

  func remove(_ item: PhotoItem) {
    perform { try library.remove(id: item.id) }
  }

  private func perform(_ action: () throws -> Void) {
    do {
      try action()
    } catch {
      errorMessage = error.localizedDescription
    }
    didChange()
  }

  private func didChange() {
    reload()
    WidgetCenter.shared.reloadTimelines(ofKind: AppConstants.widgetKind)
  }
}
