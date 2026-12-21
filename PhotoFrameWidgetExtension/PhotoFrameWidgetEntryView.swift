//
//  PhotoFrameWidgetEntryView.swift
//  PhotoFrameWidgetExtension
//
//  Created by 위대연 on 7/31/25.
//

import SwiftUI

struct PhotoFrameWidgetEntryView: View {
  var entry: PhotoEntry

  var body: some View {
    GeometryReader { geometry in
      if let image = entry.image {
        // 데스크탑 위젯이 비활성(vibrant/accented) 상태일 때 시스템이 이미지를
        // 단색으로 바꿔 회색 판처럼 보이는 것을 막고 항상 원본 색으로 그린다.
        Image(nsImage: image)
          .resizable()
          .widgetAccentedRenderingMode(.fullColor)
          .scaledToFill()
          .frame(width: geometry.size.width, height: geometry.size.height)
          .clipped()
      } else {
        Text("Empty")
          .frame(width: geometry.size.width, height: geometry.size.height)
          .background(Color.gray.opacity(0.1))
          .overlay(
            RoundedRectangle(cornerRadius: 8)
              .stroke(Color.gray, style: StrokeStyle(lineWidth: 1, dash: [5]))
          )
      }
    }
  }
}
