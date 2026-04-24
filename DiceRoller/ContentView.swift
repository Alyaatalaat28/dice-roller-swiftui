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
    @State private var isRolling = false
    @State private var rotationAngle: Double = 0
    @State private var history: [RollResult] = []

    var total: Int {
        currentValues.reduce(0, +)
    }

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

    func roll() {
        isRolling = true
        withAnimation(.easeInOut(duration: 0.4)) {
            rotationAngle += 360
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentValues = (0..<diceCount).map { _ in Int.random(in: 1...6) }
            let result = RollResult(values: currentValues, date: Date())
            history.insert(result, at: 0)
            isRolling = false
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {

                // ── Top controls ──
                VStack(spacing: 24) {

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
                                .rotationEffect(.degrees(rotationAngle))
                        }
                    }
                    .padding(.horizontal, 60)

                    VStack(spacing: 4) {
                        Text("Total")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        Text("\(total)")
                            .font(.system(size: 48, weight: .bold))
                            .foregroundColor(.indigo)
                    }

                    HStack(spacing: 16) {
                        Text("Dice: \(diceCount)")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                        Stepper("", value: $diceCount, in: 1...4)
                            .onChange(of: diceCount) { _, newValue in
                                if newValue > currentValues.count {
                                    let extra = newValue - currentValues.count
                                    currentValues += Array(repeating: 1, count: extra)
                                } else {
                                    currentValues = Array(currentValues.prefix(newValue))
                                }
                            }
                            .labelsHidden()
                    }

                    Button {
                        roll()
                    } label: {
                        Text(isRolling ? "Rolling..." : "Roll Dice 🎲")
                            .font(.title3)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(isRolling ? Color.gray : Color.indigo)
                            .cornerRadius(16)
                    }
                    .disabled(isRolling)
                    .padding(.horizontal)
                }
                .padding(.vertical, 32)
                .background(Color(.systemGroupedBackground))

                // ── History section ──
                VStack(spacing: 0) {

                    HStack {
                        Text("History")
                            .font(.headline)
                        Spacer()
                        if !history.isEmpty {
                            Button("Clear") {
                                history.removeAll()
                            }
                            .foregroundColor(.red)
                            .font(.subheadline)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 12)

                    if history.isEmpty {
                        Spacer()
                        VStack(spacing: 8) {
                            Image(systemName: "clock")
                                .font(.largeTitle)
                                .foregroundColor(.gray.opacity(0.4))
                            Text("No rolls yet")
                                .foregroundColor(.gray)
                        }
                        Spacer()
                    } else {
                        List(history) { result in
                            HStack {
                                HStack(spacing: 6) {
                                    ForEach(result.values, id: \.self) { value in
                                        Image(systemName: diceIcon(value))
                                            .foregroundColor(.indigo)
                                    }
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text("Total: \(result.total)")
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                    Text(result.formattedDate)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .listStyle(.plain)
                    }
                }                         
            }
            .navigationTitle("Dice Roller")
        }
    }
}
