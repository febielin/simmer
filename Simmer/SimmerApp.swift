import SwiftUI

extension Color {
    static let sageGreen = Color(red: 148 / 255.0, green: 160 / 255.0, blue: 120 / 255.0)
}

@main
struct SimmerApp: App {
    @StateObject private var recipeStore = RecipeStore()
    
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                RecipeHomeView()
            }
            .environmentObject(recipeStore)
        }
    }
}


#Preview("Recipe Home with Test Data") {
    let store = RecipeStore()

    // Create folders
    let folderA = RecipeFolder(id: UUID(), name: "Breakfast", description: "Most important meal of the day")
    let folderB = RecipeFolder(id: UUID(), name: "Desserts", description: "Sweet treats")
    store.addFolder(folderA)
    store.addFolder(folderB)

    // Create recipes
    var r1 = Recipe(
        name: "Carrot Cake Loaf",
        source: "Sally's Baking Addiction",
        tags: ["Gluten-Free", "Vegan"],
        originalIngredients: ["Flour", "Milk"],
        originalInstructions: ["Mix", "Cook"],
        mvpIngredients: ["Flour", "Milk"],
        mvpInstructions: ["Mix", "Cook"]
    )
    
    var r2 = Recipe(
        name: "Almond Frangipane Cake",
        source: "Sally's Baking Addiction",
        tags: ["dessert"],
        originalIngredients: ["Chocolate"],
        originalInstructions: ["Bake"],
        mvpIngredients: ["Chocolate"],
        mvpInstructions: ["Bake"]
    )
    
    let r3 = Recipe(
        name: "Salad",
        source: "Blog",
        tags: ["Lunch"],
        originalIngredients: ["Lettuce", "Tomato"],
        originalInstructions: ["Chop", "Toss"],
        mvpIngredients: ["Lettuce", "Tomato"],
        mvpInstructions: ["Chop", "Toss"]
    )

    // Assign recipes to folders
    r1.folderId = folderA.id
    r2.folderId = folderB.id

    // Add to store
    store.addRecipe(r1)
    store.addRecipe(r2)
    store.addRecipe(r3) // not in any folder

    return NavigationStack {
        RecipeHomeView()
    }
    .environmentObject(store)
}
