//
//  ContentView.swift
//  PhotoFrameWidget
//
//  Created by 위대연 on 7/22/25.
//

import SwiftUI
import UniformTypeIdentifiers
import WidgetKit

struct ContentView: View {
  @State private var image: NSImage?

  private let store = SharedImageStore.shared

  var body: some View {
    VStack {
      HStack {
        Button("이미지 변경", action: pickImage)
        Spacer()
      }

      Spacer()

      if let image {
        Image(nsImage: image)
          .resizable()
          .aspectRatio(contentMode: .fit)
          .frame(maxWidth: .infinity, maxHeight: .infinity)
      } else {
        Text("비어있는 이미지뷰")
          .frame(maxWidth: .infinity, maxHeight: .infinity)
          .background(Color.gray.opacity(0.1))
          .overlay(
            RoundedRectangle(cornerRadius: 8)
              .stroke(Color.gray, style: StrokeStyle(lineWidth: 1, dash: [5]))
          )
      }

      Spacer()
    }
    .padding()
    .onAppear { image = store.loadImage() }
  }

  private func pickImage() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.png, .jpeg, .gif, .tiff, .bmp]
    panel.allowsMultipleSelection = false
    panel.canChooseDirectories = false

    guard panel.runModal() == .OK, let url = panel.url,
          url.startAccessingSecurityScopedResource() else { return }
    defer { url.stopAccessingSecurityScopedResource() }

    guard let picked = NSImage(contentsOf: url) else { return }
    image = picked
    store.save(picked)
    WidgetCenter.shared.reloadTimelines(ofKind: AppConstants.widgetKind)
  }
}

#Preview {
  ContentView()
}
