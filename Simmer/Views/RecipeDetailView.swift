import SwiftUI

struct RecipeDetailView: View {
    let recipe: Recipe
    @EnvironmentObject var recipeStore: RecipeStore
    @State private var showingEditRecipe = false
    @State private var showingCreateCookLog = false
    @State private var showingAllLogs = false

    
    var body: some View {
        List {
            // Recipe Info Section
            Section("Recipe Info") {
                Text("Name: \(recipe.name)")
                if !recipe.source.isEmpty {
                    Text("Source: \(recipe.source)")
                }
                if !recipe.tags.isEmpty {
                    Text("Tags: \(recipe.tags.joined(separator: ", "))")
                }
            }
            

            Section("Cook Logs") {
                // Show only the most recent 3 logs
                ForEach(cookLogs.prefix(3)) { cookLog in
                    NavigationLink(destination: CookLogDetailView(cookLog: cookLog)) {
                        CookLogRowView(cookLog: cookLog)
                    }
                }

                // If there are more than 3, show "See All"
                if cookLogs.count > 3 {
                    Button(action: {
                        showingAllLogs = true
                    }) {
                        HStack {
                            Spacer()
                            Text("See All Cook Logs")
                                .font(.subheadline)
                                .foregroundColor(.blue)
                            Spacer()
                        }
                    }
                    .sheet(isPresented: $showingAllLogs) {
                        // Sheet showing all cook logs
                        NavigationStack {
                            List(cookLogs) { cookLog in
                                NavigationLink(destination: CookLogDetailView(cookLog: cookLog)) {
                                    CookLogRowView(cookLog: cookLog)
                                }
                            }
                            .navigationTitle("All Cook Logs")
                            .toolbar {
                                ToolbarItem(placement: .navigationBarTrailing) {
                                    Button("Done") { showingAllLogs = false }
                                }
                            }
                        }
                    }
                }
            }
            
            // MVP Recipe Section
            Section("MVP Recipe") {
                if !recipe.mvpIngredients.isEmpty {
                    Text("Ingredients:")
                        .font(.headline)
                    ForEach(recipe.mvpIngredients, id: \.self) { ingredient in
                        Text("• \(ingredient)")
                    }
                }
                
                if !recipe.mvpInstructions.isEmpty {
                    Text("Instructions:")
                        .font(.headline)
                        .padding(.top)
                    ForEach(Array(recipe.mvpInstructions.enumerated()), id: \.offset) { index, instruction in
                        Text("\(index + 1). \(instruction)")
                    }
                }
            }
            
            // Original Recipe Section
            Section("Original Recipe") {
                if !recipe.originalIngredients.isEmpty {
                    Text("Ingredients:")
                        .font(.headline)
                    ForEach(recipe.originalIngredients, id: \.self) { ingredient in
                        Text("• \(ingredient)")
                    }
                }
                
                if !recipe.originalInstructions.isEmpty {
                    Text("Instructions:")
                        .font(.headline)
                        .padding(.top)
                    ForEach(Array(recipe.originalInstructions.enumerated()), id: \.offset) { index, instruction in
                        Text("\(index + 1). \(instruction)")
                    }
                }
            }
            
        }
        .navigationTitle(recipe.name)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") {
                    showingEditRecipe = true
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Cook Log") {
                    showingCreateCookLog = true
                }
            }
        }
        .sheet(isPresented: $showingEditRecipe) {
            NavigationStack {
                EditRecipeView(recipe: recipe)
            }
        }
        .sheet(isPresented: $showingCreateCookLog) {
            NavigationStack {
                EditCookLogView(recipe: recipe)
            }
        }
    }
    
    private var cookLogs: [CookLog] {
        recipeStore.getCookLogs(for: recipe.id)
    }
}


#Preview("Recipe Detail") {
    let store = RecipeStore()
    let recipe = Recipe(name: "Spaghetti", source: "", tags: ["dinner"], originalIngredients: ["Pasta", "Sauce"], originalInstructions: ["Boil", "Sauce"], mvpIngredients: ["Pasta", "Sauce"], mvpInstructions: ["Boil", "Sauce"])
    store.addRecipe(recipe)
    return NavigationStack { RecipeDetailView(recipe: recipe) }
        .environmentObject(store)
}

#Preview("Cook Log Row") {
    let cookLog = CookLog(recipeId: UUID(), ingredients: ["Flour"], instructions: ["Mix"], rating: 4, notes: "Turned out great!")
    return CookLogRowView(cookLog: cookLog)
        .padding()
}

#Preview("Cook Log Detail") {
    let store = RecipeStore()
    
    let recipe = Recipe(name: "Bread", source: "", tags: [], originalIngredients: ["Flour", "Yeast"], originalInstructions: ["Mix", "Bake"], mvpIngredients: ["Flour", "Yeast"], mvpInstructions: ["Mix", "Bake"])
    
    store.addRecipe(recipe)
    
    let cookLog = CookLog(recipeId: recipe.id, ingredients: ["Flour"], instructions: ["Mix"], rating: 5, notes: "Crispy crust")
    store.addCookLog(cookLog)
    
    return NavigationStack { CookLogDetailView(cookLog: cookLog) }
        .environmentObject(store)
}
