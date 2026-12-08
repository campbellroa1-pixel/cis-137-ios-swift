import SwiftUI
import SwiftData

struct PeopleView: View {
    @Environment(\.modelContext) private var modelContext

    @Query private var people: [Person]

    init(
        searchString: String = "",
        sortOrder: [SortDescriptor<Person>] = []
    ) {
        _people = Query(
            filter: #Predicate { person in
                if searchString.isEmpty {
                    true
                } else {
                    person.name.localizedStandardContains(searchString)
                    || person.emailAddress.localizedStandardContains(searchString)
                    || person.details.localizedStandardContains(searchString)
                }
            },
            sort: sortOrder
        )
    }

    var body: some View {
        List {
            ForEach(people) { person in
                NavigationLink(value: person) {
                    Text(
                        person.name.isEmpty
                        ? "New Person"
                        : person.name
                    )
                }
            }
            .onDelete(perform: deletePeople)
        }
    }

    func deletePeople(at offsets: IndexSet) {
        for offset in offsets {
            let person = people[offset]
            modelContext.delete(person)
        }
    }
}

#Preview {
    do {
        let previewer = try Previewer()

        return PeopleView()
            .modelContainer(previewer.container)

    } catch {
        return Text(
            "Preview error: \(error.localizedDescription)"
        )
    }
}



