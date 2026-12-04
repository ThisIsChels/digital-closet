//
//  AddItemView.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/11/25.
//

import SwiftUI
import Foundation

extension UIImage {
    /// Returns a new image scaled to fill the target size, then center-cropped.
    func aspectFilled(to targetSize: CGSize) -> UIImage {
        let scale = max(targetSize.width / size.width,
                        targetSize.height / size.height)
        let scaledSize = CGSize(width: size.width * scale,
                                height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            let x = (targetSize.width - scaledSize.width) / 2.0
            let y = (targetSize.height - scaledSize.height) / 2.0
            self.draw(in: CGRect(origin: CGPoint(x: x, y: y),
                                 size: scaledSize))
        }
    }
}

struct AddItemView: View {
    // Core Data
    @Environment(\.managedObjectContext) private var viewContext
    @Environment(\.dismiss) private var dismiss
    
    // Tags
    @FetchRequest(
      sortDescriptors: [NSSortDescriptor(keyPath: \Tag.name, ascending: true)],
      animation: .default)
    private var allTags: FetchedResults<Tag>
    
    // Local
    @State private var itemName = ""
    @State private var selectedCategory = ""
    @State private var selectedSubcategory = ""
    @State private var selectedColors: Set<String> = []
    @State private var newTagName: String = ""
    @State private var selectedTags: Set<Tag> = []
    @State private var isShowNewTagField = false
    
    @State private var capturedImage: UIImage?
    @State private var isShowingCamera = false
    @State private var isShowingPhotoLibrary = false
    @State var uploadOptions = false
    
    var body: some View {
        VStack {
            Text("Add Item")
                .padding(.leading, 10)
                .font(.title)
                .frame(maxWidth: .infinity, alignment: .topLeading)
            
            ScrollView {
                VStack(spacing: 30) {
                    
                    // UPLOAD PHOTO //
                    Group {
                        if let image = capturedImage {
                            Button(action: {
                                self.uploadOptions = true
                            }) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(height: 300)
                                    
                                    Image(uiImage: image)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 300, height: 300)
                                }
                                .frame(maxWidth: .infinity)
                                .clipped()
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                .padding(.horizontal, 12)
                            }
                            .actionSheet(isPresented: $uploadOptions) {
                                ActionSheet(
                                    title: Text("Upload Options"),
                                    buttons: [
                                        .default(Text("Take a Photo"), action: {
                                            isShowingCamera = true
                                        }),
                                        .default(Text("Upload from Camera Roll"), action: {
                                            isShowingPhotoLibrary = true
                                        }),
                                        .cancel(Text("Close"), action: {
                                            self.uploadOptions = false
                                        })
                                    ]
                                )
                            }
                        } else {
                            Button(action: {
                                self.uploadOptions = true
                            }) {
                                ZStack {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))
                                        .frame(maxWidth: .infinity, minHeight: 300, maxHeight: 300)
                                        .cornerRadius(10)
                                        .padding(.horizontal, 12)
                                    
                                    Image(systemName: "camera")
                                        .font(.largeTitle)
                                        .foregroundColor(.black)
                                }
                            }
                            .actionSheet(isPresented: $uploadOptions) {
                                ActionSheet(
                                    title: Text("Upload Options"),
                                    buttons: [
                                        .default(Text("Take a Photo"), action: {
                                            isShowingCamera = true
                                        }),
                                        .default(Text("Upload from Camera Roll"), action: {
                                            isShowingPhotoLibrary = true
                                        }),
                                        .cancel({
                                            self.uploadOptions = false
                                        })
                                    ]
                                )
                            }
                        }
                    }
                    
                    // ITEM DETAILS //
                    
                    // Item Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Item Name")
                            .font(.headline)
                        TextField("", text: $itemName)
                            .padding(8)
                            .padding(.leading, 5)
                            .foregroundColor(Color.black)
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.black, lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 12)
                    
                    // Category / Subcategory
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Category / Subcategory")
                            .font(.headline)
                            .padding(.bottom, 5)
                        HStack {
                            Menu {
                                ForEach(CategoryData.categories, id: \.self) { cat in
                                    Button(cat) {
                                        selectedCategory = cat
                                        selectedSubcategory = ""
                                    }
                                }
                            } label: {
                                Label(selectedCategory.isEmpty ? "Category" : selectedCategory,
                                      systemImage: "chevron.down")
                                    .foregroundColor(
                                        selectedCategory.isEmpty ? .gray : .primary
                                    )
                            }
                            .padding(.trailing, 20)
                            
                            Menu {
                                ForEach(
                                  CategoryData.subcategoriesByCategory[selectedCategory] ?? [],
                                  id: \.self
                                ) { sub in
                                    Button(sub) {
                                        selectedSubcategory = sub
                                    }
                                }
                            } label: {
                                Label(selectedSubcategory.isEmpty ? "Subcategory" : selectedSubcategory,
                                      systemImage: "chevron.down")
                                    .foregroundColor(
                                        selectedSubcategory.isEmpty ? .gray : .primary
                                    )
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 12)
                    
                    // COLORS
                    VStack (alignment: .leading, spacing: 8) {
                        Text("Colors")
                            .font(.headline)
                        
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                ForEach(ColorData.colors, id: \.self) { color in
                                    Button(action: {
                                        if selectedColors.contains(color) {
                                            selectedColors.remove(color)
                                        } else {
                                            selectedColors.insert(color)
                                        }
                                    }) {
                                        Text(color)
                                            .font(.caption)
                                            .padding(.vertical, 6)
                                            .padding(.horizontal, 12)
                                            .background(selectedColors.contains(color) ? Color.black : Color.clear)
                                            .foregroundColor(selectedColors.contains(color) ? Color.white : Color.black)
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
                    }
                    .padding(.horizontal, 12)
                    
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
                    .padding(.horizontal, 12)
                }
                                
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
                        
                        let newItem = Item(context: viewContext)
                        newItem.id = UUID()
                        newItem.name = itemName
                        newItem.category = selectedCategory
                        newItem.subcategory = selectedSubcategory
                        newItem.color = selectedColors.joined(separator: ",")
                        newItem.dateAdded = Date()
                        if let img = capturedImage {
                            let targetSize = CGSize(width: 100, height: 100)
                            let smallImg = img.aspectFilled(to: targetSize)
                            if let data = smallImg.jpegData(compressionQuality: 0.8) {
                                newItem.imageData = data
                            }
                        }
                        
                        // Link tags via mutable set
                        let tagSet = newItem.mutableSetValue(forKey: "tags")
                        for tag in selectedTags {
                            tagSet.add(tag)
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
                .padding(.top)
            }
        }
        .sheet(isPresented: $isShowingCamera) {
            ImagePicker(sourceType: .camera, selectedImage: $capturedImage)
        }
        .sheet(isPresented: $isShowingPhotoLibrary) {
            ImagePicker(sourceType: .photoLibrary, selectedImage: $capturedImage)
        }
        .navigationBarBackButtonHidden(true)
    }
}

struct ImagePicker: UIViewControllerRepresentable {
    var sourceType: UIImagePickerController.SourceType = .camera
    @Binding var selectedImage: UIImage?
    @Environment(\.presentationMode) private var presentationMode

    // Coordinator to handle UIImagePickerControllerDelegate events.
    class Coordinator: NSObject, UINavigationControllerDelegate, UIImagePickerControllerDelegate {
        let parent: ImagePicker

        init(parent: ImagePicker) {
            self.parent = parent
        }
        
        // Called when an image is picked.
        func imagePickerController(_ picker: UIImagePickerController,
                                   didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            if let image = info[.originalImage] as? UIImage {
                parent.selectedImage = image
            }
            parent.presentationMode.wrappedValue.dismiss()
        }
        
        // Called when the user cancels.
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            parent.presentationMode.wrappedValue.dismiss()
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(parent: self)
    }
    
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let picker = UIImagePickerController()
        picker.delegate = context.coordinator
        picker.allowsEditing = false // Set to true if you want built-in editing.
        picker.sourceType = sourceType
        return picker
    }
    
    func updateUIViewController(_ uiViewController: UIImagePickerController, context: Context) {
        // No updates needed.
    }
}


#Preview {
    AddItemView()
}
