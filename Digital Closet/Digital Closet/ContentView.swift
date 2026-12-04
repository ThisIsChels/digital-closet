//
//  ContentView.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 3/24/25.
//

import SwiftUI

enum Destination: Hashable {
    case createOutfit, addItem
}

struct ContentView: View {
    let username: String
    
    @State private var selectedTab = 1 // defaults to home tab
    @State private var newButtonExpanded = false
    
    init(username: String) {
        self.username = username
        
        let appearance = UITabBarAppearance()
        appearance.backgroundColor = UIColor.black
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
    
    var body: some View {
        NavigationStack {
            
            ZStack(alignment: .bottomTrailing) {
                
                Color.white
                    .edgesIgnoringSafeArea(.all)
                
                TabView(selection: $selectedTab) {
                    
                    ClosetView()
                        .onAppear {
                            newButtonExpanded = false
                        }
                        .tabItem {
                            Image(systemName: "square.grid.2x2.fill")
                        }
                        .tag(0)
                    
                    HomeView(username: username)
                        .onAppear {
                            newButtonExpanded = false
                        }
                        .tabItem {
                            Image(systemName: "tshirt")
                        }
                        .tag(1)
                    
                    ProfileView(username: username)
                        .onAppear {
                            newButtonExpanded = false
                        }
                        .tabItem {
                            Image(systemName: "person")
                        }
                        .tag(2)
                }
                .tint(.white)
                
                .onChange(of: selectedTab) { newTab, _ in
                    if newTab == 2  {
                        newButtonExpanded = false
                    }}
                if selectedTab != 2 {
                    if newButtonExpanded {
                        // CREATE OUTFIT
                        NavigationLink(destination: CreateOutfitView()) {
                            Text("Create Outfit")
                                .foregroundColor(.black)
                                .padding(10)
                                .padding(.horizontal, 5)
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.black, lineWidth: 2)
                                )
                        }
                        .offset(x: 0, y: -190)
                        .transition(.move(edge: .bottom))
                        .padding(.trailing, 15)
                        
                        // ADD ITEM
                        NavigationLink(destination: AddItemView()) {
                            Text("Add Item")
                                .foregroundColor(.black)
                                .padding(10)
                                .padding(.horizontal, 5)
                                .background(Color.white)
                                .cornerRadius(10)
                                .overlay(RoundedRectangle(cornerRadius: 10)
                                    .stroke(Color.black, lineWidth: 2)
                                )
                        }
                        .offset(x: 0, y: -140)
                        .transition(.move(edge: .bottom))
                        .padding(.trailing, 15)
                    }
                    
                    Button(action: {
                        withAnimation {
                            newButtonExpanded.toggle()
                        }
                    }) {
                        Image(systemName: "plus")
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 24, height: 24)
                            .padding()
                            .background(Color.black)
                            .foregroundColor(.white)
                            .clipShape(Circle())
                            .rotationEffect(Angle(degrees: newButtonExpanded ? 225 : 0))
                            .shadow(radius: 4)
                    }
                    .padding(.bottom, 66)
                    .padding(.trailing, 15)
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
    }
}


#Preview {
    ContentView(username: "test")
}
