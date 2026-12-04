//
//  OutfitDetails.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/30/25.
//

import SwiftUI
import CoreData
import UIKit

struct OutfitDetails: View {
    @Environment(\.managedObjectContext) private var viewContext
    @ObservedObject var outfit: Outfit
    
    private var uniqueTags: [Tag] {
        // Pull tags directly from the outfit's tags relationship
        let tagsSet = outfit.tags as? Set<Tag> ?? []
        return tagsSet
            .sorted { ($0.name ?? "") < ($1.name ?? "") }
    }
            
    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                Text(outfit.name ?? "Unnamed Outfit")
                    .font(.title)
                
                Spacer()
                
                Button(action: {
                    outfit.favorite.toggle()
                    try? viewContext.save()
                    
                }) {
                    Image(systemName: outfit.favorite ? "heart.fill" : "heart")
                        .font(.title)
                        .foregroundColor(outfit.favorite ? .black : .black)
                }
            }
            .padding(.bottom, 15)
            
            // Text("Tags")
            
            // Reconstruct Canvas
            ZStack(alignment: .center) {
                if let canvasItems = outfit.items as? Set<CanvasItem> {
                    ForEach(Array(canvasItems).sorted { $0.id?.uuidString ?? "" < $1.id?.uuidString ?? ""}, id: \.self
                    ) { ci in
                        if let data = ci.imageData, let uiImg = UIImage(data: data) {
                            Image(uiImage: uiImg)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 380, height: 380)
                                .rotationEffect(.radians(ci.rotation))
                                .scaleEffect(CGFloat(ci.scale))
                                .offset(x: CGFloat(ci.offsetX), y: CGFloat(ci.offsetY))
                        }
                    }
                    .scaleEffect(0.6)
                }
                else {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(Color.gray.opacity(0.1))
                        .strokeBorder(Color.black, lineWidth: 1)
                }
            }
            .padding()
            .frame(width: 380, height: 380)
            .clipped()
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(Color.black, lineWidth: 1)
            )
            .padding(.bottom, 20)
            
            Text("Items")
                .font(.headline)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(outfit.items as? Set<CanvasItem> ?? []), id: \.self) { ci in
                        if let data = ci.imageData, let uiImg = UIImage(data: data) {
                            Image(uiImage: uiImg)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .cornerRadius(7)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding(.top, 20)
        .padding(.horizontal, 15)
        
    }
}

#Preview {
    // Create a preview context
    let context = PersistenceController.preview.container.viewContext
    
    // Build a sample Outfit
    let sampleOutfit = Outfit(context: context)
    sampleOutfit.id = UUID()
    sampleOutfit.name = "Summer Look"
    
    // Optionally add a sample CanvasItem
    let ci = CanvasItem(context: context)
    ci.id = UUID()
    ci.imageData = UIImage(systemName: "tshirt")!.pngData()
    ci.offsetX = 0
    ci.offsetY = 0
    ci.scale = 1
    ci.rotation = 0
    ci.outfit = sampleOutfit
    
    return OutfitDetails(outfit: sampleOutfit)
}
