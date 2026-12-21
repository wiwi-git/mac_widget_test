//
//  SelectPhotoIntent.swift
//  PhotoFrameWidget
//
//  위젯 편집 화면에서 보관함 사진을 고르기 위한 App Intents 정의.
//

import AppIntents

struct PhotoEntity: AppEntity {
  static var typeDisplayRepresentation: TypeDisplayRepresentation = "사진"
  static var defaultQuery = PhotoQuery()

  let id: UUID
  let name: String
  let thumbnailURL: URL?

  init(item: PhotoItem, library: PhotoLibrary = .shared) {
    id = item.id
    name = item.name
    thumbnailURL = library.imageURL(for: item)
  }

  var displayRepresentation: DisplayRepresentation {
    DisplayRepresentation(
      title: "\(name)",
      image: thumbnailURL.map { DisplayRepresentation.Image(url: $0) }
    )
  }
}

struct PhotoQuery: EntityQuery {
  var library: PhotoLibrary = .shared

  func entities(for identifiers: [UUID]) async throws -> [PhotoEntity] {
    let items = library.items()
    return identifiers.compactMap { id in
      items.first { $0.id == id }.map { PhotoEntity(item: $0, library: library) }
    }
  }

  func suggestedEntities() async throws -> [PhotoEntity] {
    library.items().map { PhotoEntity(item: $0, library: library) }
  }
}

struct SelectPhotoIntent: WidgetConfigurationIntent {
  static var title: LocalizedStringResource = "사진 선택"
  static var description = IntentDescription("위젯에 보여줄 사진을 보관함에서 고릅니다.")

  /// 비워 두면 가장 최근에 추가한 사진을 보여준다.
  @Parameter(title: "사진")
  var photo: PhotoEntity?

  init() {}

  init(photo: PhotoEntity?) {
    self.photo = photo
  }
}
