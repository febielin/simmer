import SwiftUI

struct TagRow: View {
    let tag: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(tag)
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.sageGreen)
                }
            }
            .padding(.vertical, 6)
        }
        .buttonStyle(.plain)
    }
}

struct FlowLayout: View {
    let tags: [String]

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 80))], alignment: .leading) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(.caption)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.sageGreen.opacity(0.2))
                    .foregroundColor(.sageGreen)
                    .clipShape(Capsule())
            }
        }
    }
}

struct EditRecipeView: View {
    let recipe: Recipe?
    private let availableTags = [
        "Gluten-Free",
        "Dairy-Free",
        "Nut-Free",
        "Egg-Free",
        "Vegan",
        "Vegetarian",
        "Keto"
    ]
    @EnvironmentObject var recipeStore: RecipeStore
    @Environment(\.dismiss) var dismiss
    
    @State private var name: String = ""
    @State private var source: String = ""
//    @State private var tags: String = ""
    @State private var selectedTags: Set<String> = []
    @State private var showTagPicker = false
    @State private var originalIngredients: String = ""
    @State private var originalInstructions: String = ""
    
    var body: some View {
        Form {
            Section("Basic Info") {
                TextField("Recipe Name", text: $name)
                TextField("Source", text: $source)

                // Selected tags display
                if !selectedTags.isEmpty {
                    FlowLayout(tags: Array(selectedTags))
                }

                Button {
                    withAnimation {
                        showTagPicker.toggle()
                    }
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.fill")
                        Text("Add Tags")
                    }
                    .foregroundColor(.sageGreen)
                }

                // Tag picker (hidden until button tapped)
                if showTagPicker {
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(availableTags, id: \.self) { tag in
                            TagRow(
                                tag: tag,
                                isSelected: selectedTags.contains(tag)
                            ) {
                                if selectedTags.contains(tag) {
                                    selectedTags.remove(tag)
                                } else {
                                    selectedTags.insert(tag)
                                }
                            }
                        }
                    }
                    .padding(.top, 8)
                }
            }
            
            Section("Original Ingredients") {
                TextEditor(text: $originalIngredients)
                    .frame(minHeight: 100)
                    .textInputAutocapitalization(.sentences)
            }
            
            Section("Original Instructions") {
                TextEditor(text: $originalInstructions)
                    .frame(minHeight: 100)
                    .textInputAutocapitalization(.sentences)
            }
            
            if recipe != nil {
                Section {
                    Button(action: {
                        deleteRecipe()
                    }) {
                        Text("Delete Recipe")
                            .bold()
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical)
                            .background(Color.red)
                            .cornerRadius(10)
                    }
                    // Remove default form row background
                    .listRowBackground(Color.clear)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle(recipe == nil ? "New Recipe" : "Edit Recipe")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Cancel") {
                    dismiss()
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    saveRecipe()
                    dismiss()
                }
            }
        }
        .onAppear {
            if let recipe = recipe {
                loadRecipe(recipe)
            }
        }
    }
    
    private func loadRecipe(_ recipe: Recipe) {
        name = recipe.name
        source = recipe.source
        selectedTags = Set(recipe.tags)

//        tags = recipe.tags.joined(separator: ", ")
        originalIngredients = recipe.originalIngredients.joined(separator: "\n")
        originalInstructions = recipe.originalInstructions.joined(separator: "\n")
    }
    
    private func saveRecipe() {
        let ingredientsArray = originalIngredients
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        let instructionsArray = originalInstructions
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        
        let tagsArray = Array(selectedTags)
        
        if let existingRecipe = recipe {
            // Update existing recipe
            var updatedRecipe = existingRecipe
            updatedRecipe.name = name
            updatedRecipe.source = source
            updatedRecipe.tags = tagsArray
            updatedRecipe.originalIngredients = ingredientsArray
            updatedRecipe.originalInstructions = instructionsArray
            // If MVP is empty, initialize it with original
            if updatedRecipe.mvpIngredients.isEmpty {
                updatedRecipe.mvpIngredients = ingredientsArray
            }
            if updatedRecipe.mvpInstructions.isEmpty {
                updatedRecipe.mvpInstructions = instructionsArray
            }
            recipeStore.updateRecipe(updatedRecipe)
        } else {
            // Create new recipe
            let newRecipe = Recipe(
                name: name,
                source: source,
                tags: tagsArray,
                originalIngredients: ingredientsArray,
                originalInstructions: instructionsArray,
                mvpIngredients: ingredientsArray,
                mvpInstructions: instructionsArray
            )
            recipeStore.addRecipe(newRecipe)
        }
    }
    
    private func deleteRecipe() {
        guard let recipe = recipe else { return }
        recipeStore.deleteRecipe(recipe)
        dismiss()
    }
    
}

#Preview("New Recipe") {
    let store = RecipeStore()
    return NavigationStack { EditRecipeView(recipe: nil) }
        .environmentObject(store)
}

#Preview("Edit Recipe") {
    let store = RecipeStore()
    let recipe = Recipe(name: "Cookies", source: "Book", tags: ["dessert"], originalIngredients: ["Flour", "Sugar"], originalInstructions: ["Mix", "Bake"], mvpIngredients: ["Flour", "Sugar"], mvpInstructions: ["Mix", "Bake"])
    store.addRecipe(recipe)
    return NavigationStack { EditRecipeView(recipe: recipe) }
        .environmentObject(store)
}
