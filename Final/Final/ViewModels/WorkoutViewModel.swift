import Foundation
import Combine

class WorkoutViewModel: ObservableObject {

    @Published var workouts: [Workout] {
        didSet {
            saveWorkouts()
        }
    }

    @Published var weeklyGoal: Int {
        didSet {
            UserDefaults.standard.set(
                weeklyGoal,
                forKey: "weeklyGoal"
            )
        }
    }

    init() {
        
        let savedName = UserDefaults.standard.string(
            forKey: "userName"
        ) ?? "FitTrack User"

        _userName = Published(initialValue: savedName)
        let savedGoal = UserDefaults.standard.integer(
            forKey: "weeklyGoal"
        )

        _weeklyGoal = Published(
            initialValue: savedGoal == 0 ? 3 : savedGoal
        )

        if let savedData = UserDefaults.standard.data(
            forKey: "savedWorkouts"
        ),
        let decodedWorkouts = try? JSONDecoder().decode(
            [Workout].self,
            from: savedData
        ) {

            _workouts = Published(
                initialValue: decodedWorkouts
            )

        } else {

            _workouts = Published(
                initialValue: [
                    Workout(
                        name: "Upper Body",
                        date: Date(),
                        exercises: [
                            Exercise(
                                name: "Bench Press",
                                muscleGroup: "Chest",
                                sets: 3,
                                reps: 10,
                                weight: 100
                            )
                        ],
                        isCompleted: false
                    )
                ]
            )
        }
    }
    // Save workouts

    func saveWorkouts() {

        if let encodedData = try? JSONEncoder().encode(workouts) {

            UserDefaults.standard.set(
                encodedData,
                forKey: "savedWorkouts"
            )
        }
    }

    // Add a new workout

    func addWorkout(
        name: String,
        exercise: String,
        muscleGroup: String,
        sets: Int,
        reps: Int,
        weight: Double
    ) {

        let newExercise = Exercise(
            name: exercise,
            muscleGroup: muscleGroup,
            sets: sets,
            reps: reps,
            weight: weight
        )

        let newWorkout = Workout(
            name: name,
            date: Date(),
            exercises: [newExercise],
            isCompleted: false
        )

        workouts.append(newWorkout)
    }

    // Complete a workout

    func completeWorkout(id: UUID) {

        if let index = workouts.firstIndex(
            where: { $0.id == id }
        ) {

            workouts[index].isCompleted = true
            workouts[index].date = Date()
        }
    }

    // Calculate completed workouts

    var completedWorkouts: [Workout] {

        workouts.filter {
            $0.isCompleted
        }
    }

    var totalWorkouts: Int {
        completedWorkouts.count
    }

    // Calculate total weight lifted

    var totalWeightLifted: Double {

        completedWorkouts.reduce(0) {
            $0 + $1.totalVolume
        }
    }

    // Calculate weekly workouts

    var weeklyWorkouts: Int {

        completedWorkouts.filter {

            Calendar.current.isDate(
                $0.date,
                equalTo: Date(),
                toGranularity: .weekOfYear
            )

        }.count
    }
    func deleteWorkouts(at offsets: IndexSet) {

        for index in offsets.sorted(by: >) {
            workouts.remove(at: index)
        }
    }
    @Published var userName: String {
        didSet {
            UserDefaults.standard.set(
                userName,
                forKey: "userName"
            )
        }
    }
}
