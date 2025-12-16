import Foundation
import SwiftUI
import Combine

final class RecipeStore: ObservableObject {
    @Published var recipes: [Recipe] = []
    @Published var cookLogs: [CookLog] = []
    @Published var folders: [RecipeFolder] = []
    
    // MARK: - Recipe Management
    
    func addRecipe(_ recipe: Recipe) {
        recipes.append(recipe)
    }
    
    func updateRecipe(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index] = recipe
        }
    }
    
    func deleteRecipe(_ recipe: Recipe) {
        recipes.removeAll { $0.id == recipe.id }
        // Also delete associated cook logs
        cookLogs.removeAll { $0.recipeId == recipe.id }
    }
    
    func getRecipe(by id: UUID) -> Recipe? {
        recipes.first { $0.id == id }
    }
    
    // MARK: - Cook Log Management
    
    func addCookLog(_ cookLog: CookLog) {
        cookLogs.append(cookLog)
    }
    
    func getCookLogs(for recipeId: UUID) -> [CookLog] {
        cookLogs.filter { $0.recipeId == recipeId }
            .sorted { $0.createdAt > $1.createdAt } // Reverse chronological order
    }
    
    func updateMVPRecipe(from cookLog: CookLog) {
        guard let recipe = getRecipe(by: cookLog.recipeId) else { return }
        var updatedRecipe = recipe
        updatedRecipe.mvpIngredients = cookLog.ingredients
        updatedRecipe.mvpInstructions = cookLog.instructions
        updateRecipe(updatedRecipe)
    }
    
    // MARK: - Folder Management
    
    func addFolder(_ folder: RecipeFolder) {
        folders.append(folder)
    }
    
    func getRecipes(in folderId: UUID) -> [Recipe] {
        recipes.filter { $0.folderId == folderId }
    }
}

