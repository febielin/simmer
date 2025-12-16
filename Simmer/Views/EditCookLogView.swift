import SwiftUI

struct EditCookLogView: View {
    let recipe: Recipe
    @EnvironmentObject var recipeStore: RecipeStore
    @Environment(\.dismiss) var dismiss
    
    @State private var ingredients: String = ""
    @State private var instructions: String = ""
    @State private var rating: Int = 0
    @State private var notes: String = ""
    
    var body: some View {
        Form {
            Section("Ingredients") {
                TextEditor(text: $ingredients)
                    .frame(minHeight: 100)
                    .textInputAutocapitalization(.sentences)
            }
            
            Section("Instructions") {
                TextEditor(text: $instructions)
                    .frame(minHeight: 100)
                    .textInputAutocapitalization(.sentences)
            }
            
            Section("Rating") {
                HStack {
                    Spacer()

                    // Numeric rating on the left
                    Text("\(rating).0")
                        .font(.title2)
                    
                    Spacer()

                    
                    // Stars
                    HStack(spacing: 8) {
                        ForEach(1...5, id: \.self) { index in
                            Image(systemName: index <= rating ? "star.fill" : "star")
                                .foregroundColor(.yellow)
                                .font(.title2)
                                .onTapGesture {
                                    rating = index
                                }
                        }
                    }
                    
                    Spacer()
                }
                .padding(.vertical, 8)
            }
            
            Section("Notes") {
                TextEditor(text: $notes)
                    .frame(height: 100)
            }
        }
        .navigationTitle("New Cook Log")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveCookLog()
                    dismiss()
                }
            }
        }
        .onAppear {
            // Initialize with MVP recipe
            ingredients = recipe.mvpIngredients.joined(separator: "\n")
            instructions = recipe.mvpInstructions.joined(separator: "\n")
        }
    }
    
    private func saveCookLog() {
        let ingredientsArray = ingredients
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        let instructionsArray = instructions
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        let cookLog = CookLog(
            recipeId: recipe.id,
            ingredients: ingredientsArray,
            instructions: instructionsArray,
            rating: rating,
            notes: notes
        )
        
        recipeStore.addCookLog(cookLog)
    }
}

struct CookLogRowView: View {
    let cookLog: CookLog
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(cookLog.createdAt, style: .date)
                .font(.headline)
            if cookLog.rating > 0 {
                Text("Rating: \(cookLog.rating)/5")
                    .font(.caption)
            }
            if !cookLog.notes.isEmpty {
                Text(cookLog.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct CookLogDetailView: View {
    let cookLog: CookLog
    @EnvironmentObject var recipeStore: RecipeStore
    
    var body: some View {
        List {
            Section("Date") {
                Text(cookLog.createdAt, style: .date)
            }
            
            Section("Rating") {
                Text("\(cookLog.rating)/5")
            }
            
            if !cookLog.notes.isEmpty {
                Section("Notes") {
                    Text(cookLog.notes)
                }
            }
            
            if !cookLog.ingredients.isEmpty {
                Section("Ingredients") {
                    ForEach(cookLog.ingredients, id: \.self) { ingredient in
                        Text("• \(ingredient)")
                    }
                }
            }
            
            if !cookLog.instructions.isEmpty {
                Section("Instructions") {
                    ForEach(Array(cookLog.instructions.enumerated()), id: \.offset) { index, instruction in
                        Text("\(index + 1). \(instruction)")
                    }
                }
            }
            
        }
        .navigationTitle("Cook Log")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Promote to MVP") {
                    recipeStore.updateMVPRecipe(from: cookLog)
                }
            }
        }
    }
}


#Preview("Edit Cook Log") {
    let store = RecipeStore()
    let sample = Recipe(id: UUID(), mvpIngredients: ["1 cup Flour"], mvpInstructions: ["Mix", "Bake"])
    NavigationStack {
        EditCookLogView(recipe: sample)
    }
    .environmentObject(store)
}
