//
//  DraggableImage.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/23/25.
//

import SwiftUI

struct DraggableImage: View {
  @Binding var item: DraggableCanvasItem

  // Gesture state
  @GestureState private var dragOffset: CGSize = .zero
  @GestureState private var gestureScale: CGFloat = 1
  @GestureState private var gestureRotation: Angle = .zero

  var body: some View {
    Image(uiImage: UIImage(data: item.imageData)!)
      .resizable()
      .scaledToFit()
      .frame(width: 100 * item.scale, height: 100 * item.scale)
      .rotationEffect(item.rotation + gestureRotation)
      .offset(x: item.offset.width + dragOffset.width,
              y: item.offset.height + dragOffset.height)
      .gesture(
        SimultaneousGesture(
          DragGesture()
            .updating($dragOffset) { value, state, _ in state = value.translation }
            .onEnded { value in
              item.offset.width += value.translation.width
              item.offset.height += value.translation.height
            },
          SimultaneousGesture(
            MagnificationGesture()
              .updating($gestureScale) { value, state, _ in state = value }
              .onEnded { value in item.scale *= value },
            RotationGesture()
              .updating($gestureRotation) { value, state, _ in state = value }
              .onEnded { value in item.rotation += value }
          )
        )
      )
  }
}
