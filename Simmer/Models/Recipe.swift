import Foundation

struct Recipe: Identifiable, Codable {
    let id: UUID
    var name: String
    var source: String
    var tags: [String]
    var originalIngredients: [String]
    var originalInstructions: [String]
    var mvpIngredients: [String]
    var mvpInstructions: [String]
    var folderId: UUID?
    
    init(
        id: UUID = UUID(),
        name: String = "",
        source: String = "",
        tags: [String] = [],
        originalIngredients: [String] = [],
        originalInstructions: [String] = [],
        mvpIngredients: [String] = [],
        mvpInstructions: [String] = [],
        folderId: UUID? = nil
    ) {
        self.id = id
        self.name = name
        self.source = source
        self.tags = tags
        self.originalIngredients = originalIngredients
        self.originalInstructions = originalInstructions
        self.mvpIngredients = mvpIngredients
        self.mvpInstructions = mvpInstructions
        self.folderId = folderId
    }
}

