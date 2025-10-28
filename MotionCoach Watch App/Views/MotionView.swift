//
//  MotionView.swift
//  MotionCoach
//
//  Created by Weeraphot Bumbaugh on 10/21/25.
//
import SwiftUI

struct MotionView: View {
    @EnvironmentObject var vm: MotionVM

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Steps")
                        .font(.system(.caption2, design: .rounded)).opacity(0.8)
                    Text(vm.stepsText)
                        .font(.system(.title2, design: .rounded).weight(.semibold))
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                        .accessibilityLabel("Steps today")
                        .accessibilityValue(vm.stepsText)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Cadence")
                        .font(.system(.caption2, design: .rounded)).opacity(0.8)
                    Text(vm.cadenceText == "--" ? "--" : "\(vm.cadenceText) spm")
                        .font(.system(.body, design: .rounded).weight(.medium))
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                        .accessibilityLabel("Cadence")
                        .accessibilityValue(vm.cadenceText == "--" ? "No data" : "\(vm.cadenceText) steps per minute")
                }
            }

            Text(vm.feedback)
                .font(.system(.footnote, design: .rounded))
                .padding(.horizontal, 8).padding(.vertical, 6)
                .background(.thinMaterial, in: Capsule())
                .accessibilityLabel("Coach")
                .accessibilityValue(vm.feedback)

            HStack {
                Button("Start") { vm.start() }
                Button("Stop") { vm.stop() }
            }
            .buttonStyle(.bordered)
            .font(.system(.footnote, design: .rounded))

            Text(vm.status)
                .font(.system(.caption2, design: .rounded)).opacity(0.7)
                .accessibilityLabel("Status")
                .accessibilityValue(vm.status)

        }
        .padding(8)
        .accessibilityElement(children: .combine)
    }
}
