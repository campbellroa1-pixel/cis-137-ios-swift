import Foundation
import SwiftData

@Model
class Person {
    var name: String = ""
    var emailAddress: String = ""
    var details: String = ""

    var metAt: Event?

    @Attribute(.externalStorage)
    var photo: Data? = nil

    init(
        name: String = "",
        emailAddress: String = "",
        details: String = "",
        metAt: Event? = nil,
        photo: Data? = nil
    ) {
        self.name = name
        self.emailAddress = emailAddress
        self.details = details
        self.metAt = metAt
        self.photo = photo
    }
}
