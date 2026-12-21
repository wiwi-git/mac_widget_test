//
//  ContentView.swift
//  PhotoFrameWidget
//
//  Created by 위대연 on 7/22/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
  @State private var model = PhotoLibraryModel()
  @State private var renaming: PhotoItem?
  @State private var newName = ""

  private let columns = [GridItem(.adaptive(minimum: 140, maximum: 200), spacing: 12)]

  var body: some View {
    Group {
      if model.items.isEmpty {
        ContentUnavailableView {
          Label("보관함이 비어 있어요", systemImage: "photo.on.rectangle.angled")
        } description: {
          Text("사진을 추가한 뒤, 데스크탑 위젯을 우클릭 → 위젯 편집에서 사진을 고르세요.")
        } actions: {
          Button("사진 추가", action: pickImages)
        }
      } else {
        ScrollView {
          LazyVGrid(columns: columns, spacing: 12) {
            ForEach(model.items) { item in
              PhotoCell(item: item, image: model.thumbnails[item.id])
                .contextMenu {
                  Button("이름 변경") {
                    newName = item.name
                    renaming = item
                  }
                  Divider()
                  Button("삭제", role: .destructive) { model.remove(item) }
                }
            }
          }
          .padding()
        }
      }
    }
    .frame(minWidth: 480, minHeight: 360)
    .toolbar {
      ToolbarItem {
        Button(action: pickImages) {
          Label("사진 추가", systemImage: "plus")
        }
      }
    }
    .alert("이름 변경", isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })) {
      TextField("이름", text: $newName)
      Button("취소", role: .cancel) {}
      Button("저장") {
        if let renaming { model.rename(renaming, to: newName) }
      }
    }
    .alert("오류", isPresented: Binding(get: { model.errorMessage != nil }, set: { if !$0 { model.errorMessage = nil } })) {
      Button("확인", role: .cancel) {}
    } message: {
      Text(model.errorMessage ?? "")
    }
  }

  private func pickImages() {
    let panel = NSOpenPanel()
    panel.allowedContentTypes = [.image]
    panel.allowsMultipleSelection = true
    panel.canChooseDirectories = false
    guard panel.runModal() == .OK else { return }
    model.add(urls: panel.urls)
  }
}

private struct PhotoCell: View {
  let item: PhotoItem
  let image: NSImage?

  var body: some View {
    VStack(spacing: 6) {
      Color.gray.opacity(0.1)
        .aspectRatio(1, contentMode: .fit)
        .overlay {
          if let image {
            Image(nsImage: image)
              .resizable()
              .scaledToFill()
          } else {
            Image(systemName: "photo")
              .foregroundStyle(.secondary)
          }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10))
      Text(item.name)
        .font(.caption)
        .lineLimit(1)
        .truncationMode(.middle)
    }
  }
}

#Preview {
  ContentView()
}
