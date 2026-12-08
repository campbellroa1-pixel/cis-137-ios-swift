import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct EditPersonView: View {
    @Environment(\.modelContext) private var modelContext

    @Bindable var person: Person

    @Binding var navigationPath: NavigationPath

    @Query(sort: [
        SortDescriptor(\Event.name),
        SortDescriptor(\Event.location)
    ])
    private var events: [Event]

    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        Form {
            Section("Photo") {
                if let imageData = person.photo,
                   let uiImage = UIImage(data: imageData) {

                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 250)
                }

                PhotosPicker(
                    selection: $selectedItem,
                    matching: .images
                ) {
                    Label(
                        "Select a photo",
                        systemImage: "person"
                    )
                }

                if person.photo != nil {
                    Button(
                        "Remove photo",
                        role: .destructive
                    ) {
                        person.photo = nil
                        selectedItem = nil
                    }
                }
            }

            Section("Personal Information") {
                TextField(
                    "Name",
                    text: $person.name
                )
                .textContentType(.name)

                TextField(
                    "Email address",
                    text: $person.emailAddress
                )
                .textContentType(.emailAddress)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
            }

            Section("Where did you meet them?") {
                Picker(
                    "Met at",
                    selection: $person.metAt
                ) {
                    Text("Unknown event")
                        .tag(Optional<Event>.none)

                    if events.isEmpty == false {
                        Divider()

                        ForEach(events) { event in
                            Text(event.name)
                                .tag(Optional(event))
                        }
                    }
                }

                Button(
                    "Add a new event",
                    action: addEvent
                )
            }

            Section("Notes") {
                TextField(
                    "Details about this person",
                    text: $person.details,
                    axis: .vertical
                )
            }
        }
        .navigationTitle("Edit Person")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(for: Event.self) { event in
            EditEventView(event: event)
        }
        .onChange(of: selectedItem) {
            loadPhoto()
        }
    }

    func addEvent() {
        let event = Event()

        modelContext.insert(event)

        navigationPath.append(event)
    }

    func loadPhoto() {
        Task { @MainActor in
            do {
                person.photo = try await selectedItem?
                    .loadTransferable(type: Data.self)
            } catch {
                print("Photo loading failed: \(error)")
            }
        }
    }
}

#Preview {
    do {
        let previewer = try Previewer()

        return EditPersonView(
            person: previewer.person,
            navigationPath: .constant(NavigationPath())
        )
        .modelContainer(previewer.container)

    } catch {
        return Text(
            "Preview error: \(error.localizedDescription)"
        )
    }
}



