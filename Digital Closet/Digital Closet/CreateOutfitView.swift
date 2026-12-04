//
//  CreateOutfitView.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/11/25.
//

import SwiftUI
import CoreData

struct DraggableCanvasItem: Identifiable {
  let id: UUID
  let imageData: Data
  var offset: CGSize = .zero
    var scale: Double = 1.0
  var rotation: Angle = .zero
}

struct CreateOutfitView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var outfitName: String = ""
    
    @Environment(\.dismiss) private var dismiss
    
    // Fetch all saved items from Core Data
    @FetchRequest(sortDescriptors: [NSSortDescriptor(keyPath: \Item.dateAdded, ascending: true)], animation: .default)
    private var savedItems: FetchedResults<Item>
    
    // On the canvas, hold a list of chosen canvas items
    @State private var canvasItems: [DraggableCanvasItem] = []
    
    // Tags
    @FetchRequest(
      sortDescriptors: [NSSortDescriptor(keyPath: \Tag.name, ascending: true)],
      animation: .default)
    private var allTags: FetchedResults<Tag>
    @State private var newTagName: String = ""
    @State private var selectedTags: Set<Tag> = []
    @State private var isShowNewTagField = false
    
    var body: some View {
        
        VStack {
            Text("Create Outfit")
                .padding(.leading, 15)
                .font(.title)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            
            ScrollView {
                // Canvas area + name input
                VStack(spacing: 20) {
                    
                    Text("Canvas")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .font(.headline)
                    
                    // Canvas container
                    ZStack(alignment: .center) {
                        // Canvas border
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(Color.gray.opacity(0.1))
                            .strokeBorder(Color.black, lineWidth: 1)
                        
                        // Draggable items on canvas
                        ForEach($canvasItems) { $ci in
                            DraggableImage(item: $ci)
                        }
                    }
                    .clipped()
                    .frame(width: 380, height: 380)
                    
                    // Outfit name input
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Outfit Name")
                            .font(.headline)
                        TextField("", text: $outfitName)
                            .padding(8)
                            .padding(.leading, 5)
                            .foregroundColor(Color.black)
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.black, lineWidth: 1)
                            )
                    }
                    
                    // TAGS
                    VStack (alignment: .leading, spacing: 8) {
                        Text("Tags")
                            .font(.headline)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                // "+ New" button first
                                Button(action: {
                                    withAnimation {
                                        isShowNewTagField.toggle()
                                    }
                                }) {
                                    Text("+ Tag")
                                        .font(.caption)
                                        .padding(.vertical, 6)
                                        .padding(.horizontal, 12)
                                        .background(Color.clear)
                                        .foregroundColor(.black)
                                        .cornerRadius(20)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 20)
                                                .stroke(Color.black, lineWidth: 1)
                                        )
                                }
                                
                                // Existing tags
                                ForEach(allTags, id: \.self) { tag in
                                    Button(action: {
                                        if selectedTags.contains(tag) {
                                            selectedTags.remove(tag)
                                        } else {
                                            selectedTags.insert(tag)
                                        }
                                    }) {
                                        Text(tag.name ?? "")
                                            .font(.caption)
                                            .padding(.vertical, 6)
                                            .padding(.horizontal, 12)
                                            .background(selectedTags.contains(tag) ? Color.black : Color.clear)
                                            .foregroundColor(selectedTags.contains(tag) ? Color.white : Color.black)
                                            .cornerRadius(20)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 20)
                                                    .stroke(Color.black, lineWidth: 1)
                                            )
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .padding(.horizontal, 5)
                        
                        // New tag entry field
                        if isShowNewTagField {
                            HStack {
                                TextField("New tag", text: $newTagName)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                Button("Add") {
                                    guard !newTagName.isEmpty else { return }
                                    let t = Tag(context: viewContext)
                                    t.name = newTagName
                                    try? viewContext.save()
                                    newTagName = ""
                                    isShowNewTagField = false
                                }
                            }
                            .padding(.top, 8)
                        }
                    }
                    
                    // Items list - don't like the look of this but we're leaving it for now
                    VStack(alignment: .leading) {
                        Text("Items")
                            .font(.headline)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack {
                                ForEach(savedItems) { coreItem in
                                    if let data = coreItem.imageData {
                                        Image(uiImage: UIImage(data: data)!)
                                            .resizable()
                                            .frame(width: 60, height: 60)
                                            .cornerRadius(10)
                                            .onTapGesture {
                                                // add to canvas with defaul transform
                                                let newCI = DraggableCanvasItem(
                                                    id: UUID(),
                                                    imageData: data
                                                )
                                                canvasItems.append(newCI)
                                            }
                                    }
                                }
                            }
                            .padding()
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                // SAVE and CANCEL //
                HStack {
                    Button(action: {
                        dismiss()
                    }) {
                        Text("Cancel")
                    }
                    .foregroundColor(.black)
                    .padding(10)
                    .padding(.horizontal, 5)
                    .overlay(RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.black, lineWidth: 2)
                    )
                    .padding(.leading, 25)
                    
                    Spacer()
                    
                    Button(action: {
                        print("Save clicked")
                        
                        let newOutfit = Outfit(context: viewContext)
                        newOutfit.id = UUID()
                        newOutfit.name = outfitName
                        
                        for ci in canvasItems {
                            let cdItem = CanvasItem(context: viewContext)
                            cdItem.id = ci.id
                            cdItem.imageData = ci.imageData
                            cdItem.offsetX = Double(ci.offset.width)
                            cdItem.offsetY = Double(ci.offset.height)
                            cdItem.scale = Double(ci.scale)
                            cdItem.rotation = ci.rotation.radians
                            cdItem.outfit = newOutfit
                        }
                        
                        do {
                            try viewContext.save()
                            dismiss()
                        } catch {
                            print("Core Data save failed: \(error)")
                        }
                    }) {
                        Text("Save")
                    }
                    .foregroundColor(.white)
                    .padding(10)
                    .padding(.horizontal, 5)
                    .background(RoundedRectangle(cornerRadius: 10)
                        .fill(Color.black)
                    )
                    .padding(.trailing, 25)
                }
            }
        }
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    CreateOutfitView()
}
