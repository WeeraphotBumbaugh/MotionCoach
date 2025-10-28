//
//  MotionCoachApp.swift
//  MotionCoach Watch App
//
//  Created by Weeraphot Bumbaugh on 10/21/25.
//
import SwiftUI

@main
struct MotionCoachApp: App {
    @Environment(\.scenePhase) private var phase
    @StateObject private var vm = MotionVM()
    var body: some Scene {
        WindowGroup {
            MotionView()
                .environmentObject(vm)
                .onChange(of: phase) { _, newPhase in
                    if newPhase == .background { vm.stop() }
                }
        }
    }
}
