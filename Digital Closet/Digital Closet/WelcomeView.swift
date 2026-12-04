//
//  WelcomeView.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/21/25.
//

import SwiftUI

struct WelcomeView: View {
    
    @AppStorage("username") private var storedUsername: String = ""
    @State private var inputName: String = ""
    
    var body: some View {
        NavigationStack {
            
            ZStack {
                Color.black
                    .ignoresSafeArea()
                VStack {
                    VStack(alignment: .leading, spacing: 15) {
                        Text("Hello!")
                            .font(.system(size: 50))
                            .fontWeight(.bold)
                            .padding(.bottom, 30)
                                                
                        Text("Welcome to the Digital Closet!")
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("An app to help you organize your clothing!")
                            .padding(.bottom, 20)
                        
                        Text("What can we call you?")
                        TextField("Enter your name", text: $inputName)
                            .padding(8)
                            .padding(.leading, 5)
                            .foregroundColor(Color.white)
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white, lineWidth: 1)
                            )
                    }
                    .padding(.top, 40)
                    
                    Spacer()
                    
                    NavigationLink(destination:
                        ContentView(username: storedUsername)
                            .navigationBarBackButtonHidden(true)
                    ) {
                        Text("Get started!")
                            .foregroundColor(.white)
                            .padding(10)
                            .padding(.horizontal, 5)
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10)
                                .stroke(Color.white, lineWidth: 2)
                            )
                    }
                    .simultaneousGesture(TapGesture().onEnded {
                      storedUsername = inputName
                    })
                    .padding(.bottom, 20)
                }
                .padding(.horizontal, 10)
                .foregroundStyle(.white)
            }
        }
    }
}

#Preview {
    WelcomeView()
}
