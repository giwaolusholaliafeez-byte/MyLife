//
//  MyLifeApp.swift
//  MyLife - Complete App
//

import SwiftUI

@main
struct MyLifeApp: App {
    @StateObject private var appViewModel = AppViewModel()
    @StateObject private var locationManager = LocationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appViewModel)
                .environmentObject(locationManager)
                .onAppear {
                    locationManager.requestLocation()
                    appViewModel.loadData()
                }
        }
    }
}
