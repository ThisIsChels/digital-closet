//
//  ProfileView.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/5/25.
//

import SwiftUI
struct ProfileView: View {
    
    let username : String
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Hello, \(username)!")
                    .font(.title)
                    .bold()
                    .padding(.top)
                
                Text("You can edit your profile and closet here!")
                    .font(.subheadline)
                Group {
                    NavigationLink(destination: EditItemsView()) {
                        HStack {
                            Text("Edit Items")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .modifier(ProfileButtonStyle())
                    }
                    NavigationLink(destination: EditOutfitsView()) {
                        HStack {
                            Text("Edit Outfits")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .modifier(ProfileButtonStyle())
                    }
                    NavigationLink(destination: EditTagsView()) {
                        HStack {
                            Text("Edit Tags")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .modifier(ProfileButtonStyle())
                    }
                }
                Divider().padding(.vertical)
                Group {
                    NavigationLink(destination: ThemeSettingsView()) {
                        HStack {
                            Text("Theme")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .modifier(ProfileButtonStyle())
                    }
                    NavigationLink(destination: ChangeNameView()) {
                        HStack {
                            Text("Change Name")
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        .modifier(ProfileButtonStyle())
                    }
                }
                Spacer()
            }
            .padding()
        }
    }
}
struct ProfileButtonStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding()
            .frame(maxWidth: .infinity)
            .background(Color.white) // White background
            .cornerRadius(10)
            .overlay( RoundedRectangle(cornerRadius: 10)
                        .stroke(Color.black, lineWidth: 2) // Black border
            )
            .foregroundColor(.black) // Text color should be black
    }
}
// Placeholder views
struct EditItemsView: View {
    var body: some View {
        Text("Edit Items View")
    }
}
struct EditOutfitsView: View {
    var body: some View {
        Text("Edit Outfits View")
    }
}
struct EditTagsView: View {
    var body: some View {
        Text("Edit Tags View")
    }
}
struct ThemeSettingsView: View {
    var body: some View {
        Text("Theme Settings View")
    }
}
struct ChangeNameView: View {
    var body: some View {
        Text("Change Name View")
    }
}

#Preview {
    ProfileView(username: "Chelsey")
}
