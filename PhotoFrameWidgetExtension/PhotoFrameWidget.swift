//
//  PhotoFrameWidget.swift
//  PhotoFrameWidgetExtension
//
//  Created by 위대연 on 7/22/25.
//

import SwiftUI
import WidgetKit

struct PhotoEntry: TimelineEntry {
  let date: Date
  let content: WidgetPhotoContent
}

struct PhotoProvider: AppIntentTimelineProvider {
  private let library = PhotoLibrary.shared

  func placeholder(in context: Context) -> PhotoEntry {
    PhotoEntry(date: .now, content: .emptyLibrary)
  }

  func snapshot(for configuration: SelectPhotoIntent, in context: Context) async -> PhotoEntry {
    entry(for: configuration)
  }

  func timeline(for configuration: SelectPhotoIntent, in context: Context) async -> Timeline<PhotoEntry> {
    Timeline(entries: [entry(for: configuration)], policy: .never)
  }

  private func entry(for configuration: SelectPhotoIntent) -> PhotoEntry {
    PhotoEntry(
      date: .now,
      content: WidgetPhotoResolver.resolve(selectedID: configuration.photo?.id, library: library)
    )
  }
}

struct PhotoFrameWidget: Widget {
  var body: some WidgetConfiguration {
    AppIntentConfiguration(kind: AppConstants.widgetKind, intent: SelectPhotoIntent.self, provider: PhotoProvider()) { entry in
      PhotoFrameWidgetEntryView(entry: entry)
        .containerBackground(.background, for: .widget)
    }
    .configurationDisplayName("Photo Frame")
    .description("보관함에서 고른 사진을 테두리 없이 꽉 차게 보여줍니다. 우클릭 → 위젯 편집에서 사진을 고르세요.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    .contentMarginsDisabled()
  }
}
