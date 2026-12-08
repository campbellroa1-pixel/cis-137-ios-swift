// Final Project
// Antonio Campbell-Rodriguez
// 12/12/2026

import SwiftUI

struct ContentView: View {
    @StateObject var viewModel = WorkoutViewModel()

    var body: some View {
        TabView {
            HomeView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "house.fill")
                    Text("Home")
                }

            WorkoutsView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "dumbbell.fill")
                    Text("Workouts")
                }

            ProgressScreen(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text("Progress")
                }

            ProfileView(viewModel: viewModel)
                .tabItem {
                    Image(systemName: "person.fill")
                    Text("Profile")
                }
        }
        .accentColor(.green)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Home Screen

struct HomeView: View {
    @ObservedObject var viewModel: WorkoutViewModel

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 25) {

                    Text("Welcome, \(viewModel.userName)!")
                        .font(.largeTitle)
                        .bold()

                    Text("Your fitness journey starts here.")
                        .foregroundColor(.gray)

                    // Weekly Activity
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Weekly Activity")
                            .font(.headline)

                        Text("\(viewModel.weeklyWorkouts) of \(viewModel.weeklyGoal) workouts completed")

                        ProgressView(
                            value: min(
                                Double(viewModel.weeklyWorkouts),
                                Double(viewModel.weeklyGoal)
                            ),
                            total: Double(max(viewModel.weeklyGoal, 1))
                        )
                        .progressViewStyle(
                            LinearProgressViewStyle(tint: .green)
                        )
                    }
                    .padding()
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(15)

                    // Today's Workout with Logo
                    HStack(alignment: .center) {

                        VStack(alignment: .leading, spacing: 10) {
                            Text("Today's Workout")
                                .font(.headline)

                            if let workout = viewModel.workouts.first(where: {
                                !$0.isCompleted
                            }) {
                                Text(workout.name)
                                    .font(.title3)
                                    .bold()

                                Text("\(workout.exercises.count) exercises")
                                    .foregroundColor(.gray)

                                Button("Mark as Completed") {
                                    viewModel.completeWorkout(id: workout.id)
                                }
                                .foregroundColor(.green)

                            } else {
                                Text("No upcoming workouts.")
                                    .foregroundColor(.gray)
                            }
                        }

                        Spacer()

                        Image("FitTrackLogo")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 100, height: 100)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(15)

                    // Total Completed Workouts
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Total Completed Workouts")
                            .font(.headline)

                        Text("\(viewModel.totalWorkouts)")
                            .font(.system(size: 35, weight: .bold))
                            .foregroundColor(.green)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(15)

                    // Workout Image
                    Image("WorkoutImage")
                        .resizable()
                        .scaledToFill()
                        .frame(height: 200)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .cornerRadius(15)
                        .padding(.top, 5)
                }
                .padding()
            }
            .navigationBarTitle("FitTrack", displayMode: .inline)
        }
    }
}

// MARK: - Workouts Screen

struct WorkoutsView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var showingAddWorkout = false

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.workouts) { workout in
                    VStack(alignment: .leading, spacing: 10) {

                        Text(workout.name)
                            .font(.headline)

                        ForEach(workout.exercises) { exercise in
                            VStack(alignment: .leading, spacing: 5) {
                                Text(exercise.name)
                                    .font(.subheadline)
                                    .bold()

                                Text("Muscle Group: \(exercise.muscleGroup)")
                                    .foregroundColor(.gray)

                                Text("Sets: \(exercise.sets) | Reps: \(exercise.reps)")
                                    .foregroundColor(.gray)

                                Text("Weight: \(exercise.weight, specifier: "%.1f") lbs")
                                    .foregroundColor(.gray)

                                Text("Total Volume: \(exercise.totalVolume, specifier: "%.1f") lbs")
                                    .foregroundColor(.green)
                            }
                        }

                        if workout.isCompleted {
                            Text("Completed")
                                .foregroundColor(.green)
                                .bold()
                        } else {
                            Button("Mark as Completed") {
                                viewModel.completeWorkout(id: workout.id)
                            }
                            .foregroundColor(.green)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .onDelete(perform: viewModel.deleteWorkouts)
            }
            .navigationBarTitle("Workouts")
            .navigationBarItems(
                trailing: Button(action: {
                    showingAddWorkout = true
                }) {
                    Image(systemName: "plus")
                        .foregroundColor(.green)
                }
            )
            .sheet(isPresented: $showingAddWorkout) {
                AddWorkoutView(viewModel: viewModel)
            }
        }
    }
}

// MARK: - Add Workout Screen

struct AddWorkoutView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @Environment(\.presentationMode) var presentationMode

    @State private var workoutName = ""
    @State private var exerciseName = ""
    @State private var muscleGroup = ""
    @State private var sets = "3"
    @State private var reps = "10"
    @State private var weight = "0"

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Workout Information")) {
                    TextField("Workout Name", text: $workoutName)
                }

                Section(header: Text("Exercise Information")) {
                    TextField("Exercise Name", text: $exerciseName)
                    TextField("Muscle Group", text: $muscleGroup)

                    TextField("Sets", text: $sets)
                        .keyboardType(.numberPad)

                    TextField("Reps", text: $reps)
                        .keyboardType(.numberPad)

                    TextField("Weight (lbs)", text: $weight)
                        .keyboardType(.decimalPad)
                }

                Button("Save Workout") {
                    if !workoutName.trimmingCharacters(in: .whitespaces).isEmpty &&
                        !exerciseName.trimmingCharacters(in: .whitespaces).isEmpty &&
                        !muscleGroup.trimmingCharacters(in: .whitespaces).isEmpty {

                        viewModel.addWorkout(
                            name: workoutName,
                            exercise: exerciseName,
                            muscleGroup: muscleGroup,
                            sets: max(1, Int(sets) ?? 1),
                            reps: max(1, Int(reps) ?? 1),
                            weight: max(0, Double(weight) ?? 0)
                        )

                        presentationMode.wrappedValue.dismiss()
                    }
                }
                .foregroundColor(.green)
            }
            .navigationBarTitle("Add Workout", displayMode: .inline)
            .navigationBarItems(
                leading: Button("Cancel") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
        }
    }
}

// MARK: - Progress Screen

struct ProgressScreen: View {
    @ObservedObject var viewModel: WorkoutViewModel

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    Text("Your Progress")
                        .font(.largeTitle)
                        .bold()

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Completed Workouts")
                            .font(.headline)

                        Text("\(viewModel.totalWorkouts)")
                            .font(.system(size: 35, weight: .bold))
                            .foregroundColor(.green)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(15)

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Total Weight Lifted")
                            .font(.headline)

                        Text("\(viewModel.totalWeightLifted, specifier: "%.1f") lbs")
                            .font(.system(size: 30, weight: .bold))
                            .foregroundColor(.green)
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.gray.opacity(0.15))
                    .cornerRadius(15)

                    Text("Workout History")
                        .font(.title2)
                        .bold()

                    ForEach(viewModel.completedWorkouts.reversed()) { workout in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(workout.name)
                                .font(.headline)

                            Text(workout.date, style: .date)
                                .foregroundColor(.gray)

                            Text("Total Volume: \(workout.totalVolume, specifier: "%.1f") lbs")
                                .foregroundColor(.green)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.15))
                        .cornerRadius(15)
                    }
                }
                .padding()
            }
            .navigationBarTitle("Progress", displayMode: .inline)
        }
    }
}

// MARK: - Profile Screen

struct ProfileView: View {
    @ObservedObject var viewModel: WorkoutViewModel
    @State private var editedName = ""

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Profile")) {
                    TextField("Enter your name", text: $editedName)

                    Button("Save Name") {
                        let cleanedName = editedName.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        )

                        if !cleanedName.isEmpty {
                            viewModel.userName = cleanedName
                        }
                    }
                    .foregroundColor(.green)

                    Text("Current Name: \(viewModel.userName)")
                        .foregroundColor(.gray)
                }

                Section(header: Text("Fitness Goals")) {
                    Stepper(
                        "Weekly Goal: \(viewModel.weeklyGoal) workouts",
                        value: $viewModel.weeklyGoal,
                        in: 1...14
                    )

                    Text("Completed this week: \(viewModel.weeklyWorkouts)")
                }

                Section(header: Text("About")) {
                    Text("FitTrack")
                    Text("Version 1.0")
                    Text("Stay consistent. Keep improving.")
                }
            }
            .navigationBarTitle("Profile")
            .onAppear {
                editedName = viewModel.userName
            }
        }
    }
}

