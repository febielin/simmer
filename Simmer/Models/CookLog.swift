import Foundation

struct CookLog: Identifiable, Codable {
    let id: UUID
    let recipeId: UUID
    var ingredients: [String]
    var instructions: [String]
    var rating: Int
    var notes: String
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        recipeId: UUID,
        ingredients: [String] = [],
        instructions: [String] = [],
        rating: Int = 0,
        notes: String = "",
        createdAt: Date = Date()
    ) {
        self.id = id
        self.recipeId = recipeId
        self.ingredients = ingredients
        self.instructions = instructions
        self.rating = rating
        self.notes = notes
        self.createdAt = createdAt
    }
}

