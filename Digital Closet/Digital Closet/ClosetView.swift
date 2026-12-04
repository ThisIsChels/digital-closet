//
//  ClosetView.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/5/25.
//

import SwiftUI
import CoreData

public let ItemCategories = ["Tops", "Bottoms", "Dresses", "Outerwear", "Shoes", "Accessories"]

struct ClosetView: View {
    @State private var selectedTab: Int = 0
    @State private var search: String = ""
    
    var body: some View {
        
        VStack {
            
            HStack(spacing: 0) {
                Button(action: {
                    selectedTab = 0
                }) {
                    Text("Outfits")
                        .fontWeight(selectedTab == 0 ? .bold : .regular)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedTab == 0 ? Color.black : Color.clear)
                        .foregroundColor(selectedTab == 0 ? Color.white : Color.black)
                        .cornerRadius(10)
                }
                Button(action: {
                    selectedTab = 1
                }) {
                    Text("Items")
                        .fontWeight(selectedTab == 1 ? .bold : .regular)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(selectedTab == 1 ? Color.black : Color.clear)
                        .foregroundColor(selectedTab == 1 ? Color.white : Color.black)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal)
            .padding(.top)
            
            HStack {
                Image(systemName: "magnifyingglass")
                TextField("Search", text: $search)
            }
            .padding(8)
            .padding(.leading, 5)
            .foregroundColor(Color.black)
            .overlay(RoundedRectangle(cornerRadius: 10)
                .stroke(Color.black, lineWidth: 0.5)
            )
            .padding(.horizontal, 16)
            .padding(.bottom, -7)
            .padding(.top, 10)
                        
            if selectedTab == 0 {
                OutfitView()
            } else {
                ItemsView()
            }
        }
    }
}

// ------ OUTFITS VIEW ------ //

struct OutfitView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Tag.name, ascending: true)],
        animation: .default)
    private var allTags: FetchedResults<Tag>
    @State private var selectedTag: Tag? = nil
    
    @State var detailsPopover = false
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Outfit.dateAdded, ascending: true)], animation: .default)
    private var outfits: FetchedResults<Outfit>
    
    @State private var selectedOutfit: Outfit? = nil
        
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        
        // filters
        VStack(spacing: -15) {
            // Tag filters
            ScrollView(.horizontal, showsIndicators: true) {
                HStack(spacing: 10) {
                    Button(action: {
                        withAnimation {
                            selectedTag = nil
                        }
                    }) {
                        Text("All")
                            .foregroundColor(selectedTag == nil ? .white : .black)
                            .padding(10)
                            .padding(.horizontal, 5)
                            .background(selectedTag == nil ? Color.black : Color.clear)
                            .cornerRadius(25)
                            .overlay(RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.black, lineWidth: 2)
                            )
                    }
                    ForEach(allTags, id: \.self) { tag in
                        Button(action: {
                            withAnimation {
                                selectedTag = (selectedTag == tag ? nil : tag)
                            }
                        }) {
                            Text(tag.name ?? "")
                                .foregroundColor(selectedTag == tag ? .white : .black)
                                .padding(10)
                                .padding(.horizontal, 5)
                                .background(selectedTag == tag ? Color.black : Color.clear)
                                .cornerRadius(25)
                                .overlay(RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.black, lineWidth: 2)
                                )
                        }
                    }
                }
                .padding()
            }
        
        } // end filters
        
        // OUTFITS LIST
        ScrollView {
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(outfits) { outfit in
                    
                    Button(action:{
                        selectedOutfit = outfit
                    }) {
                        OutfitCard(outfit: outfit)
                    }
                }
            }
            .padding()
        }
        .popover(item: $selectedOutfit) { outfit in
            OutfitDetails(outfit: outfit)
        }
    }
}

// ------ ITEMS VIEW ------ //

struct ItemsView: View {
    
    @State private var showSubcategory: Bool = false
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
      entity: Item.entity(),
      sortDescriptors: [
        NSSortDescriptor(keyPath: \Item.dateAdded, ascending: true)],animation: .default)
    var items: FetchedResults<Item>
    
    @State private var selectedItem: Item? = nil
    @State private var selectedCategory: String? = nil
    @State private var selectedSubcategory: String? = nil
    
    private var filteredItems: [Item] {
        items.filter { item in
            // If category is selected, only inclue matching items
            if let cat = selectedCategory, item.category != cat {
                return false
            }
            // if a subcategory is selected, only include matching items
            if let sub = selectedSubcategory, !sub.isEmpty, item.subcategory != sub {
                return false
            }
            return true
        }
    }
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        
        // filters
        VStack(spacing: -15) {
            
            // Category filters
            ScrollView(.horizontal, showsIndicators: true) {
                HStack(spacing: 10) {
                    Button(action: {
                        withAnimation {
                            selectedCategory = nil
                            selectedSubcategory = nil
                            showSubcategory = false
                        }
                    }) {
                        Text("All")
                            .foregroundColor(selectedCategory == nil ? .white : .black)
                            .padding(10)
                            .padding(.horizontal, 5)
                            .background(selectedCategory == nil ? Color.black : Color.clear)
                            .cornerRadius(25)
                            .overlay(RoundedRectangle(cornerRadius: 25)
                                .stroke(Color.black, lineWidth: 2)
                            )
                    }
                    
                    ForEach(ItemCategories, id: \.self) { cat in
                        
                        Button(action: {
                            withAnimation {
                                selectedCategory = cat
                                selectedSubcategory = nil
                                showSubcategory = true
                            }
                        }) {
                            Text(cat)
                                .foregroundColor(selectedCategory == cat ? .white : .black)
                                .padding(10)
                                .padding(.horizontal, 5)
                                .background(selectedCategory == cat ? Color.black : Color.clear)
                                .cornerRadius(25)
                                .overlay(RoundedRectangle(cornerRadius: 25)
                                    .stroke(Color.black, lineWidth: 2)
                                )
                        }
                    }
                }
                .padding()
            }
            
            // Sub category filters
            if showSubcategory {
                ScrollView(.horizontal, showsIndicators: true) {
                    HStack(spacing: 10) {
                        ForEach(CategoryData.subcategoriesByCategory[selectedCategory!] ?? [], id: \.self) { sub in
                            Button(action: {
                                withAnimation {
                                    selectedSubcategory = sub
                                }
                            }) {
                                Text(sub)
                                    .foregroundColor(selectedSubcategory == sub ? .white : .black)
                                    .padding(10)
                                    .padding(.horizontal, 5)
                                    .background(selectedSubcategory == sub ? Color.black : Color.clear)
                                    .cornerRadius(25)
                                    .overlay(RoundedRectangle(cornerRadius: 25)
                                        .stroke(Color.black, lineWidth: 2)
                                    )
                            }
                        }
                    }
                    .padding()
                }
            }
        
        } // end filters
        
        ScrollView {
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(filteredItems) { item in
                    Button(action: {
                        selectedItem = item
                    }) {
                        if let data = item.imageData,
                           let uiImage = UIImage(data: data) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 175, height: 175)
                                .cornerRadius(10)
                        } else {
                            Rectangle()
                                .fill(Color.gray.opacity(0.4))
                                .frame(width: 175, height: 175)
                                .cornerRadius(10)
                        }
                    }
                }
            }
            .padding()
        }
        .popover(item: $selectedItem) { item in
            VStack(alignment: .leading, spacing: 10) {
                Text(item.name ?? "Unnamed")
                    .font(.headline)
                Text("Category: \(item.category ?? "")")
                Text("Subcategory: \(item.subcategory ?? "")")
                if let data = item.imageData,
                   let uiImage = UIImage(data: data) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 200)
                        .cornerRadius(10)
                }
                // Show colors
                if let colorString = item.color, !colorString.isEmpty {
                    Text("Color(s): \(colorString)")
                }
                // Show tags
                if let tagsSet = item.tags as? Set<Tag>, !tagsSet.isEmpty {
                    let tagNames = tagsSet.compactMap { $0.name }.sorted().joined(separator: ", ")
                    Text("Tags: \(tagNames)")
                }
                Text("Added: \(item.dateAdded ?? Date(), formatter: DateFormatter.shortDate)")
            }
            .padding()
            .frame(maxWidth: 300)
        }
    }
}

private extension DateFormatter {
    static let shortDate: DateFormatter = {
        let df = DateFormatter()
        df.dateStyle = .short
        df.timeStyle = .none
        return df
    }()
}

#Preview {
    ClosetView()
}
