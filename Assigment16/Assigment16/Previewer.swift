import SwiftData

@MainActor
struct Previewer {
    let container: ModelContainer
    let event: Event
    let person: Person

    init() throws {
        let config = ModelConfiguration(
            isStoredInMemoryOnly: true
        )

        let schema = Schema([
            Person.self,
            Event.self
        ])

        container = try ModelContainer(
            for: schema,
            configurations: [config]
        )

        event = Event(
            name: "Dimension Jump",
            location: "Nottingham"
        )

        person = Person(
            name: "Dave Lister",
            emailAddress: "dave@reddwarf.com",
            details: "Met at Dimension Jump.",
            metAt: event
        )

        container.mainContext.insert(event)
        container.mainContext.insert(person)
    }
}


