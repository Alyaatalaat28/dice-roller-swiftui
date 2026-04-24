//
//  ContentView.swift
//  DiceRoller
//
//  Created by Alyaa on 4/24/26.
//

import SwiftUI
struct ContentView: View {
    @State private var diceCount = 2
    @State private var currentValues: [Int] = [1, 1]

    // Maps a dice value (1-6) to its SF Symbol name
    func diceIcon(_ value: Int) -> String {
        switch value {
        case 1: return "die.face.1.fill"
        case 2: return "die.face.2.fill"
        case 3: return "die.face.3.fill"
        case 4: return "die.face.4.fill"
        case 5: return "die.face.5.fill"
        default: return "die.face.6.fill"
        }
    }

    var body: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible()), count: 2),
            spacing: 16
        ) {
            ForEach(0..<diceCount, id: \.self) { index in
                Image(systemName: diceIcon(currentValues[index]))
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 80, height: 80)
                    .foregroundColor(.indigo)
            }
        }
        .padding(.horizontal, 60)
    }
    @State private var isRolling = false
    @State private var rotationAngle: Double = 0
    @State private var history: [RollResult] = []

    var total: Int {
        currentValues.reduce(0, +)
    }

    func roll() {
        isRolling = true

        // 1. Animate a 360° spin
        withAnimation(.easeInOut(duration: 0.4)) {
            rotationAngle += 360
        }

        // 2. After 0.3s, assign real random values
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentValues = (0..<diceCount).map { _ in Int.random(in: 1...6) }
            let result = RollResult(values: currentValues, date: Date())
            history.insert(result, at: 0)  // newest first
            isRolling = false
        }
    }
}
