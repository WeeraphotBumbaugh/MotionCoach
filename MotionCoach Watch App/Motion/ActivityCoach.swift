//
//  ActivityCoach.swift
//  MotionCoach
//
//  Created by Weeraphot Bumbaugh on 10/21/25.
//
struct ActivityCoach {
    func message(cadenceSPM: Double?, recentStepDelta: Int) -> String {
        guard let spm = cadenceSPM else {
            return recentStepDelta > 0 ? "Nice start!" : "Ready when you are"
        }
        switch spm {
        case ..<40:   return recentStepDelta > 0 ? "Easy does it" : "Let’s get moving"
        case 40..<80: return "Warming up"
        case 80..<110:return "On track"
        case 110...:  return "Great pace!"
        default:      return "Keep going!"
        }
    }
}
