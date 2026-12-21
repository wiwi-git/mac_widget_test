//
//  WidgetPhotoResolver.swift
//  PhotoFrameWidget
//
//  위젯 설정값(선택한 사진 id)으로 실제로 보여줄 내용을 정한다.
//

import AppKit

enum WidgetPhotoContent {
  case photo(NSImage)
  /// 보관함이 비어 있음
  case emptyLibrary
  /// 고른 사진이 보관함에서 삭제됨
  case missingSelection
}

enum WidgetPhotoResolver {
  static func resolve(selectedID: UUID?, library: PhotoLibrary) -> WidgetPhotoContent {
    if let selectedID {
      guard let image = library.image(for: selectedID) else { return .missingSelection }
      return .photo(image)
    }
    // 고르지 않았으면 가장 최근 사진
    guard let latest = library.items().first,
          let image = library.image(for: latest.id) else { return .emptyLibrary }
    return .photo(image)
  }
}
