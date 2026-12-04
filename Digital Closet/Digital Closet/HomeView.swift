//
//  HomeView.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/5/25.
//

import SwiftUI
import CoreLocation

struct WeatherResponse: Codable {
    let main: Main
    let weather: [Weather]
}

struct Main: Codable {
    let temp: Double
}

struct Weather: Codable {
    let icon: String
}

@MainActor
class WeatherViewModel: ObservableObject {
    @Published var temperature: String = "--"
    @Published var weatherIcon: String = "cloud.fill"
    
    // Fetch weather info from OpenWeatherMap
    func fetchWeather(latitude: Double, longitude: Double) async {
        let apiKey = Secrets.openWeatherAPIKey
        let urlString = "https://api.openweathermap.org/data/2.5/weather?lat=\(latitude)&lon=\(longitude)&units=imperial&appid=\(apiKey)"
        guard let url = URL(string: urlString) else {
            print("Invalid URL")
            return
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            if let httpResp = response as? HTTPURLResponse, httpResp.statusCode == 200 {
                let decoded = try JSONDecoder().decode(WeatherResponse.self, from: data)
                // Update UI
                temperature = "\(Int(decoded.main.temp))°F"
                if let iconCode = decoded.weather.first?.icon {
                    weatherIcon = Self.mapIconCodeToSFSymbol(iconCode: iconCode)
                }
            } else {
                print("Error fetching weather: \(response)")
            }
        } catch {
            print("Weather fetch error: \(error.localizedDescription)")
        }
        
        print("GOT TEMP: ", temperature)
        print("GOT ICON: ", weatherIcon)
    }
    
    // Map OpenWeatherMap icon codes to SF Symbols
    static func mapIconCodeToSFSymbol(iconCode: String) -> String {
        switch iconCode {
        case "01d": return "sun.max.fill"
        case "01n": return "moon.fill"
        case "02d": return "cloud.sun.fill"
        case "02n": return "cloud.moon.fill"
        case "03d", "03n", "04d", "04n": return "cloud.fill"
        case "09d", "09n", "10d", "10n": return "cloud.rain.fill"
        case "11d", "11n": return "cloud.bolt.fill"
        case "13d", "13n": return "snow"
        case "50d", "50n": return "cloud.fog.fill"
        default: return "questionmark"
        }
    }
}

// MARK: - Location Manager

class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    @Published var location: CLLocation?
    
    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        if status == .authorizedAlways || status == .authorizedWhenInUse {
            manager.startUpdatingLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        // Use the first location update
        location = locations.first
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }

    func requestLocationPermissions() {
        manager.requestWhenInUseAuthorization()
        manager.startUpdatingLocation()
    }
}

struct HomeView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
      sortDescriptors: [NSSortDescriptor(keyPath: \Outfit.dateAdded, ascending: false)],
      predicate: NSPredicate(format: "favorite == YES"),
      animation: .default)
    private var favoriteOutfits: FetchedResults<Outfit>
    
    // Fetch all outfits for random selection
    @FetchRequest(
      sortDescriptors: [NSSortDescriptor(keyPath: \Outfit.dateAdded, ascending: false)],
      animation: .default)
    private var allOutfits: FetchedResults<Outfit>

    // Holds the randomly picked outfit
    @State private var randomOutfit: Outfit? = nil
    
    let username : String
    
    @StateObject private var weatherVM = WeatherViewModel()
    @StateObject private var locationManager = LocationManager()
    
    @State private var detailsPopover = false
    @State private var selectedOutfit: Outfit?
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        ScrollView {
            VStack {
                Text("Digital Closet")
                    .padding(.leading, 10)
                    .font(.title)
                    .frame(maxWidth: .infinity, alignment: .topLeading)
                
                // FLOATING BAR
                HStack {
                    Text("Hello, \(username)!")
                        .padding(.leading, 10)
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                    // Current weather based on location
                    Text(weatherVM.temperature)
                        .font(.system(size: 20))
                    Image(systemName: weatherVM.weatherIcon)
                        .padding(.trailing, 12)
                }
                .frame(width: .infinity, height: 50)
                .background(Color.black)
                .foregroundColor(.white)
                .cornerRadius(10)
                .padding(12)
                .padding(.top, -12)
                
                HStack {
                    Text("Today's Pick")
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .font(.system(size: 24))
                    
                    Button(action: {
                        print("Question button clicked")
                    }) {
                        Image(systemName: "questionmark.bubble")
                            .foregroundColor(.black)
                            .font(.system(size: 24))
                    }
                    
                    Button(action: {
                        // Pick a random outfit from all saved outfits
                        if let outfit = allOutfits.randomElement() {
                            randomOutfit = outfit
                        }
                    }) {
                        Image(systemName: "shuffle")
                            .foregroundColor(.black)
                            .font(.system(size: 24))
                    }
                }
                .padding(.leading, 12)
                .padding(.trailing, 12)
                
                if let outfit = randomOutfit {
                    Button(action: {
                        detailsPopover = true
                    }) {
                        VStack {
                            ZStack(alignment: .center) {
                                if let canvasItems = outfit.items as? Set<CanvasItem> {
                                    ForEach(Array(canvasItems).sorted { $0.id?.uuidString ?? "" < $1.id?.uuidString ?? ""}, id: \.self
                                    ) { ci in
                                        if let data = ci.imageData, let uiImg = UIImage(data: data) {
                                            Image(uiImage: uiImg)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 380, height: 380)
                                                .rotationEffect(.radians(ci.rotation))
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
                                .fill(Color.gray.opacity(0.1))
                            )
                            .padding(.bottom, 20)
                            
                            VStack {
                                Text("Outfit Name")
                                Text("# items")
                                    .padding(.leading, -30)
                            }
                            .padding(.leading, 5)
                            .font(.system(size: 18))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.bottom, 3)
                        }
                        .padding(3)
                        .overlay(RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.black, lineWidth: 1)
                        )
                        .padding(.horizontal, 12)
                    }
                    .popover(item: $selectedOutfit, arrowEdge: .bottom) { outfit in
                        OutfitDetails(outfit: outfit)
                    }
                }
                
                VStack {
                    Label("Favorites", systemImage:"heart.fill")
                        .padding(.leading, 10)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .font(.system(size: 24))
                        .padding(.bottom, -10)
                    
                    if favoriteOutfits.isEmpty {
                        Text("No favorite outfits yet.")
                            .font(.headline)
                            .foregroundColor(.secondary)
                            .padding(.top, 20)
                    } else {
                        LazyVGrid(columns: columns, spacing: 15) {
                            ForEach(favoriteOutfits) { outfit in
                                Button(action:{
                                    selectedOutfit = outfit
                                }) {
                                    OutfitCard(outfit: outfit)
                                }

                            }
                        }
                        .padding()
                        .popover(item: $selectedOutfit) { outfit in
                            OutfitDetails(outfit: outfit)
                        }
                    }
                }
                .padding(.top, 20)
            }
        }
        .onAppear {
            locationManager.requestLocationPermissions()
            if randomOutfit == nil && !allOutfits.isEmpty {
                randomOutfit = allOutfits.randomElement()
            }
        }
        .task {
            // Wait until a location is available
            while locationManager.location == nil {
                try? await Task.sleep(nanoseconds: 100_000_000)
            }
            if let loc = locationManager.location {
                await weatherVM.fetchWeather(latitude: loc.coordinate.latitude,
                                             longitude: loc.coordinate.longitude)
            }
        }
    }
}

#Preview {
    HomeView(username: "Chelsey")
}
