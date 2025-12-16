import SwiftUI

struct RecipeHomeView: View {
    @EnvironmentObject var recipeStore: RecipeStore
    @State private var showingCreateRecipe = false
    
    var body: some View {
        ScrollView {
            let columns = [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ]
            LazyVGrid(columns: columns, spacing: 12) {
                // Folder tiles first
                ForEach(recipeStore.folders) { folder in
                    NavigationLink(destination: FolderDetailView(folder: folder)) {
                        FolderTileView(folder: folder)
                    }
                }
                // Recipe tiles after
                ForEach(recipeStore.recipes) { recipe in
                    NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                        RecipeTileView(recipe: recipe)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .navigationTitle("My Recipes")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    showingCreateRecipe = true
                }) {
                    Image(systemName: "plus")
                        .foregroundColor(.white)
                        .padding(5)
                        .background(Color.sageGreen)
                        .clipShape(Circle())
                }
            }
        }
        .sheet(isPresented: $showingCreateRecipe) {
            NavigationStack {
                EditRecipeView(recipe: nil)
            }
        }
    }
    
    private var recipesNotInFolders: [Recipe] {
        recipeStore.recipes.filter { $0.folderId == nil }
    }
}

struct FolderDetailView: View {
    let folder: RecipeFolder
    @EnvironmentObject var recipeStore: RecipeStore
    
    var body: some View {
        ScrollView {
            let columns = [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ]
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(recipeStore.getRecipes(in: folder.id)) { recipe in
                    NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
                        RecipeTileView(recipe: recipe)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.top, 8)
        }
        .navigationTitle(folder.name)
    }
}

struct FolderTileView: View {
    let folder: RecipeFolder
    
    var body: some View {
        VStack(spacing: 8) {
                        
            Image(systemName: "folder.fill")
                .font(.system(size: 36, weight: .semibold))
                .foregroundColor(.sageGreen) 
                .padding(.bottom, 3)
            
           
            Text(folder.name)
                .font(.headline)
                .foregroundStyle(.black)
                .lineLimit(1)
            
            if let description = folder.description, !description.isEmpty {
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.gray)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .frame(height: 120)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(.secondarySystemBackground))
        )
    }
}

#Preview("Recipe Home") {
    let store = RecipeStore()
    // Create folders
    let folderA = RecipeFolder(id: UUID(), name: "Breakfast", description: "Most important meal of the day")
    let folderB = RecipeFolder(id: UUID(), name: "Desserts", description: "Sweet treats")
    store.addFolder(folderA)
    store.addFolder(folderB)
    
    // Create recipes
    var r1 = Recipe(name: "Almond Frangipane Cake", source: "Family", tags: ["Gluten-Free", "Vegan", "Dairy-Free", "Vegetarian"], originalIngredients: ["Flour", "Milk"], originalInstructions: ["Mix", "Cook"], mvpIngredients: ["Flour", "Milk"], mvpInstructions: ["Mix", "Cook"])
    var r2 = Recipe(name: "Brownies", source: "Sally's Baking Addiction", tags: ["dessert"], originalIngredients: ["Choc"], originalInstructions: ["Bake"], mvpIngredients: ["Choc"], mvpInstructions: ["Bake"])
    let r3 = Recipe(name: "Salad", source: "Blog", tags: ["lunch"], originalIngredients: ["Lettuce", "Tomato"], originalInstructions: ["Chop", "Toss"], mvpIngredients: ["Lettuce", "Tomato"], mvpInstructions: ["Chop", "Toss"])
    
    // Assign recipes to folders
    r1.folderId = folderA.id
    r2.folderId = folderB.id
    
    // Add to store
    store.addRecipe(r1)
    store.addRecipe(r2)
    store.addRecipe(r3) // not in any folder
    
    return NavigationStack { RecipeHomeView() }
        .environmentObject(store)
}

#Preview("Folder Detail") {
    let store = RecipeStore()
    let folder = RecipeFolder(id: UUID(), name: "Desserts")
    store.addFolder(folder)
    let r1 = Recipe(name: "Brownies", source: "Sally's Baking Addiction", tags: [], originalIngredients: ["Choc"], originalInstructions: ["Bake"], mvpIngredients: ["Choc"], mvpInstructions: ["Bake"])
    var r1WithFolder = r1
    r1WithFolder.folderId = folder.id
    store.addRecipe(r1WithFolder)
    return NavigationStack { FolderDetailView(folder: folder) }
        .environmentObject(store)
}
