//
//  RollResult.swift
//  DiceRoller
//
//  Created by Alyaa on 4/24/26.
//
import Foundation

struct RollResult: Identifiable {
    let id = UUID()
    let values: [Int]
    let date: Date
    
    var total: Int {
        values.reduce(0, +)
    }
    
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

