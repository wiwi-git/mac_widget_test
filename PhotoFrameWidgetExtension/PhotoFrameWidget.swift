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
  let image: NSImage?
}

struct PhotoProvider: TimelineProvider {
  private let store = SharedImageStore.shared

  func placeholder(in context: Context) -> PhotoEntry {
    PhotoEntry(date: .now, image: nil)
  }

  func getSnapshot(in context: Context, completion: @escaping (PhotoEntry) -> Void) {
    completion(PhotoEntry(date: .now, image: store.loadImage()))
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<PhotoEntry>) -> Void) {
    let entry = PhotoEntry(date: .now, image: store.loadImage())
    completion(Timeline(entries: [entry], policy: .never))
  }
}

struct PhotoFrameWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: AppConstants.widgetKind, provider: PhotoProvider()) { entry in
      PhotoFrameWidgetEntryView(entry: entry)
        .containerBackground(.background, for: .widget)
    }
    .configurationDisplayName("Photo Frame")
    .description("선택한 이미지를 테두리 없이 꽉 차게 보여줍니다.")
    .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    .contentMarginsDisabled()
  }
}
