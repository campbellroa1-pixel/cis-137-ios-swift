import Foundation

struct Exercise: Identifiable, Codable {
    var id = UUID()

    var name: String
    var muscleGroup: String
    var sets: Int
    var reps: Int
    var weight: Double

    var totalVolume: Double {
        Double(sets * reps) * weight
    }
}

struct Workout: Identifiable, Codable {
    var id = UUID()

    var name: String
    var date: Date
    var exercises: [Exercise]
    var isCompleted: Bool

    var totalVolume: Double {
        exercises.reduce(0) {
            $0 + $1.totalVolume
        }
    }
}
