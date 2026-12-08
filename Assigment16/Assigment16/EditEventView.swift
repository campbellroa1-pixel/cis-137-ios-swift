import SwiftUI
import SwiftData

struct EditEventView: View {
    @Bindable var event: Event

    var body: some View {
        Form {
            Section("Event Information") {
                TextField(
                    "Name of event",
                    text: $event.name
                )

                TextField(
                    "Location",
                    text: $event.location
                )
            }
        }
        .navigationTitle("Edit Event")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    do {
        let previewer = try Previewer()

        return EditEventView(event: previewer.event)
            .modelContainer(previewer.container)

    } catch {
        return Text(
            "Preview error: \(error.localizedDescription)"
        )
    }
}



