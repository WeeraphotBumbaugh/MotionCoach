//
//  MotionVM.swift
//  MotionCoach
//
//  Created by Weeraphot Bumbaugh on 10/21/25.
//
import Foundation
import CoreMotion

@MainActor
final class MotionVM: ObservableObject {
    @Published var stepsText = "0"
    @Published var cadenceText = "--"
    @Published var feedback = "Ready when you are"
    @Published var status = "Not started"

    private let service = PedometerService()
    private let coach = ActivityCoach()

    private var lastSteps = 0
    private var lastUpdate: Date? = nil

    private var tickTimer: Timer? = nil      // 1 Hz freshness ticker
    private var demoTimer: Timer? = nil      // simulator-only
    private var isRunning = false

    private let staleAfter: TimeInterval = 5

    #if targetEnvironment(simulator)
    private let useDemo = true
    #else
    private let useDemo = false
    #endif

    func start() {
        guard !isRunning else { return }
        isRunning = true
        status = "Live"
        lastSteps = 0
        lastUpdate = nil
        feedback = "Ready when you are"
        cadenceText = "--"
        startTicking()

        #if targetEnvironment(simulator)
        status = "Demo"
        startDemo()
        #else
        service.requestAuthIfNeeded { [weak self] err in
            guard let self else { return }
            switch err {
            case .some(.notAvailable):
                self.status = "Not available"
                self.stop()
            case .some(.notAuthorized):
                self.status = "Not authorized"
                self.stop()
            case .some(.other):
                self.status = "Error"
                self.stop()
            case .none:
                self.service.start(onUpdate: { [weak self] data in
                    guard let self else { return }
                    Task { @MainActor in
                        let steps = data.numberOfSteps.intValue
                        let cadence = data.currentCadence?.doubleValue ?? .nan // steps/sec
                        let spm = cadence.isNaN ? nil : cadence * 60.0

                        self.stepsText = Self.format(steps)
                        self.cadenceText = spm.map { String(Int(round($0))) } ?? "--"

                        let delta = max(0, steps - self.lastSteps)
                        self.feedback = self.coach.message(cadenceSPM: spm, recentStepDelta: delta)
                        self.lastSteps = steps
                        self.lastUpdate = Date()
                        if self.status == "No data yet" { self.status = "Live" }
                    }
                }, onError: { [weak self] mErr in
                    guard let self else { return }
                    Task { @MainActor in
                        switch mErr {
                        case .notAvailable: self.status = "Not available"
                        case .notAuthorized: self.status = "Not authorized"
                        case .other: self.status = "Error"
                        }
                        self.stop()
                    }
                })
            }
        }
        #endif
    }

    func stop() {
        guard isRunning else { return } // idempotent
        isRunning = false
        service.stop()
        stopTicking()
        stopDemo()
        status = "Stopped"
    }

    // MARK: - Freshness ticker (Swift 6 safe)
    private func startTicking() {
        stopTicking()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                guard self.isRunning else { return }
                if let last = self.lastUpdate {
                    if Date().timeIntervalSince(last) > self.staleAfter {
                        self.cadenceText = "--"
                    }
                } else {
                    self.status = self.useDemo ? "Demo" : "No data yet"
                }
            }
        }
        RunLoop.main.add(tickTimer!, forMode: .common)
    }
    private func stopTicking() { tickTimer?.invalidate(); tickTimer = nil }

    // MARK: - Simulator demo
    private func startDemo() {
        stopDemo()
        var demoSteps = 0
        var phase: Double = 0

        demoTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor in
                guard self.isRunning else { return }
                phase += 0.25
                let spm = max(0, 65 + 55 * sin(phase))       // ~65–120 spm wave
                let stepsThisSecond = Int(spm / 60.0)
                demoSteps += stepsThisSecond

                self.stepsText = Self.format(demoSteps)
                self.cadenceText = stepsThisSecond > 0 ? String(Int(round(spm))) : "--"

                let delta = stepsThisSecond
                let spmForCoach: Double? = stepsThisSecond > 0 ? spm : nil
                self.feedback = self.coach.message(cadenceSPM: spmForCoach, recentStepDelta: delta)

                self.lastSteps = demoSteps
                self.lastUpdate = Date()
            }
        }
        RunLoop.main.add(demoTimer!, forMode: .common)
    }
    private func stopDemo() { demoTimer?.invalidate(); demoTimer = nil }

    // MARK: - Formatting
    private static func format(_ n: Int) -> String {
        switch n {
        case 0..<1000: return "\(n)"
        case 1000..<10_000: return String(format: "%.1fK", Double(n)/1000.0)
        default: return "\(n/1000)K"
        }
    }
}
