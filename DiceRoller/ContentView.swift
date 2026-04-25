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

    func updateDiceCount(_ newCount: Int) {
        // Fix: always rebuild array from scratch based on new count
        if newCount > currentValues.count {
            let extra = newCount - currentValues.count
            currentValues += Array(repeating: 1, count: extra)
        } else {
            currentValues = Array(currentValues.prefix(newCount))
        }
        diceCount = newCount
    }

    func roll() {
        guard !isRolling else { return }
        isRolling = true

        withAnimation(.easeInOut(duration: 0.5)) {
            rotationAngle += 360
        }

        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            await MainActor.run {
                currentValues = (0..<diceCount).map { _ in Int.random(in: 1...6) }
                isRolling = false
            }
        }
    }

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.indigo.opacity(0.9), Color.purple.opacity(0.8)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 48) {

                // ── Title ──
                VStack(spacing: 4) {
                    Text("🎲 Dice Roller")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                    Text("How lucky are you?")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 20)

                // ── Dice Grid ──
                LazyVGrid(
                    columns: Array(repeating: GridItem(.flexible()), count: 2),
                    spacing: 20
                ) {
                    ForEach(0..<diceCount, id: \.self) { index in
                        ZStack {
                            RoundedRectangle(cornerRadius: 20)
                                .fill(.white.opacity(0.15))
                                .frame(width: 110, height: 110)

                            Image(systemName: diceIcon(currentValues[index]))
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: 70, height: 70)
                                .foregroundColor(.white)
                                .rotationEffect(.degrees(rotationAngle))
                        }
                    }
                }
                .padding(.horizontal, diceCount == 1 ? 100 : 40)

                // ── Total ──
                VStack(spacing: 6) {
                    Text("TOTAL")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white.opacity(0.6))
                        .kerning(2)
                    Text("\(total)")
                        .font(.system(size: 64, weight: .bold))
                        .foregroundColor(.white)
                }

                // ── Dice Count Selector ──
                VStack(spacing: 12) {
                    Text("Number of Dice")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                        .kerning(1)

                    HStack(spacing: 16) {
                        ForEach(1...4, id: \.self) { count in
                            Button {
                                withAnimation(.spring()) {
                                    updateDiceCount(count)
                                }
                            } label: {
                                Text("\(count)")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundColor(diceCount == count ? .indigo : .white)
                                    .frame(width: 52, height: 52)
                                    .background(
                                        diceCount == count
                                        ? Color.white
                                        : Color.white.opacity(0.15)
                                    )
                                    .clipShape(Circle())
                            }
                        }
                    }
                }

                // ── Roll Button ──
                Button {
                    roll()
                } label: {
                    HStack(spacing: 12) {
                        if isRolling {
                            ProgressView()
                                .tint(.indigo)
                        }
                        Text(isRolling ? "Rolling..." : "Roll Dice")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.indigo)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 18)
                    .background(.white)
                    .cornerRadius(20)
                    .shadow(color: .black.opacity(0.2), radius: 10, x: 0, y: 4)
                }
                .disabled(isRolling)
                .padding(.horizontal, 32)
                .scaleEffect(isRolling ? 0.96 : 1.0)
                .animation(.easeInOut(duration: 0.1), value: isRolling)

                Spacer()
            }
        }
    }
}
