//
//  PedometerService.swift
//  MotionCoach
//
//  Created by Weeraphot Bumbaugh on 10/21/25.
import CoreMotion

enum MotionError: Error { case notAvailable, notAuthorized, other(Error) }

final class PedometerService: ObservableObject {
    private let pedometer = CMPedometer()
    func isAvailable() -> Bool { CMPedometer.isStepCountingAvailable() }

    // Triggers the Motion & Fitness prompt on device; simulator skips cleanly.
    func requestAuthIfNeeded(completion: @escaping (MotionError?) -> Void) {
        guard isAvailable() else { completion(.notAvailable); return }

        #if targetEnvironment(simulator)
        completion(nil) // simulator can't prompt
        #else
        let now = Date()
        // Try a short window; if the system defers, fall back to start-of-day.
        pedometer.queryPedometerData(from: now.addingTimeInterval(-60), to: now) { _, err in
            DispatchQueue.main.async {
                if let err {
                    let a = CMPedometer.authorizationStatus()
                    completion((a == .denied || a == .restricted) ? .notAuthorized : .other(err))
                } else {
                    // If prompt didn’t appear yet on some devices, force a wider query.
                    self.pedometer.queryPedometerData(from: Calendar.current.startOfDay(for: now), to: now) { _, err2 in
                        DispatchQueue.main.async {
                            if let err2 {
                                let a = CMPedometer.authorizationStatus()
                                completion((a == .denied || a == .restricted) ? .notAuthorized : .other(err2))
                            } else {
                                completion(nil) // authorized / allowed
                            }
                        }
                    }
                }
            }
        }
        #endif
    }

    func start(from start: Date = Date(),
               onUpdate: @escaping (CMPedometerData) -> Void,
               onError: @escaping (MotionError) -> Void) {
        guard isAvailable() else { onError(.notAvailable); return }

        let auth = CMPedometer.authorizationStatus()
        if auth == .denied || auth == .restricted {
            onError(.notAuthorized)
            return
        }

        pedometer.startUpdates(from: start) { data, error in
            if let error { DispatchQueue.main.async { onError(.other(error)) }; return }
            if let data { DispatchQueue.main.async { onUpdate(data) } }
        }
    }

    func stop() { pedometer.stopUpdates() }
}
