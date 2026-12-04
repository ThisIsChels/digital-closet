//
//  OutfitCard.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 5/3/25.
//

import SwiftUI
import CoreData

struct OutfitCard: View {
  @ObservedObject var outfit: Outfit

  var body: some View {
      VStack {
          // Reconstruct saved canvas
          ZStack {
              if let canvasItems = outfit.items as? Set<CanvasItem> {
                  ForEach(Array(canvasItems)
                              .sorted(by: { $0.id?.uuidString ?? "" < $1.id?.uuidString ?? "" }),
                          id: \.self) { ci in
                      if let data = ci.imageData, let uiImg = UIImage(data: data) {
                          Image(uiImage: uiImg)
                              .resizable()
                              .scaledToFit()
                              .frame(width: 175, height: 175)
                              .rotationEffect(.radians(ci.rotation))
                              .offset(x: CGFloat(ci.offsetX), y: CGFloat(ci.offsetY))
                      }
                  }
              }
          }
          .frame(width: 175, height: 175)
          .scaleEffect(0.4)
          .clipped()
          .cornerRadius(10)

          VStack(alignment: .leading, spacing: 4) {
              Text(outfit.name ?? "Unnamed")
              Text("\((outfit.items as? Set<CanvasItem>)?.count ?? 0) items")
          }
          .padding(.leading, 5)
          .font(.caption)
          .foregroundColor(.black)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding(.bottom, 3)
      }
      .padding(3)
      .overlay(
          RoundedRectangle(cornerRadius: 12)
              .stroke(Color.black, lineWidth: 1)
      )
  }

  @ViewBuilder
  private func outfitCanvasPreview(_ outfit: Outfit) -> some View {
    ZStack {
      if let items = outfit.items as? Set<CanvasItem> {
        ForEach(Array(items).sorted(by: { $0.id! < $1.id! }), id: \.self) { ci in
          if let data = ci.imageData, let uiImg = UIImage(data: data) {
            Image(uiImage: uiImg)
              .resizable()
              .scaledToFill()
              .frame(width: 175, height: 175)
              .rotationEffect(.radians(ci.rotation))
              .scaleEffect(CGFloat(ci.scale))
              .offset(x: CGFloat(ci.offsetX), y: CGFloat(ci.offsetY))
          }
        }
      } else {
        Rectangle()
          .fill(Color.gray.opacity(0.2))
          .frame(width: 175, height: 175)
      }
    }
    .frame(width: 175, height: 175)
    .clipped()
    .cornerRadius(12)
  }
}

struct OutfitCard_Previews: PreviewProvider {
  static var previews: some View {
    // Create a mock Outfit in a preview context as before
    let context = PersistenceController.preview.container.viewContext
    let outfit = Outfit(context: context)
    outfit.id = UUID(); outfit.name = "Demo"
    return OutfitCard(outfit: outfit)
      .previewLayout(.sizeThatFits)
      .padding()
  }
}
