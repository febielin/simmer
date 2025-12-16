//
//  TagView.swift
//  Simmer
//
//  Created by Febie Lin on 12/14/25.
//
import SwiftUI

struct TagView: View {
    let text: String
    
    var body: some View {
        Text(text.uppercased()) // optional: make text uppercase
            .font(.system(size: 10, weight: .medium))
            .foregroundColor(.white)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.sageGreen)
            )
            .fixedSize(horizontal: true, vertical: false)
    }
}

struct RecipeTileView: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(spacing: 8) {
            
            Spacer()
            
            // name
            Text(recipe.name)
                .font(.headline)
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .minimumScaleFactor(0.5)
            
            Text(recipe.source)
                .font(.caption)
                .foregroundStyle(.gray)
                .lineLimit(1)
                .truncationMode(.tail)
            
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 60), alignment: .center)],
                alignment: .center,
                spacing: 6
            ) {
                ForEach(recipe.tags, id: \.self) { tag in
                    TagView(text: tag)
                }
            }
            .frame(maxWidth: .infinity)


            
            Spacer()
            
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

struct RecipeCardView: View {
    let recipe: Recipe
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(recipe.name)
                .font(.headline)
            if !recipe.source.isEmpty {
                Text(recipe.source)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview("Recipe Card") {
    let sample = Recipe(name: "Almond Frangipane Cake", source: "Sally's Baking Addiction", tags: ["Gluten-free", "Vegan"], originalIngredients: ["Flour", "Milk"], originalInstructions: ["Mix", "Cook"], mvpIngredients: ["Flour", "Milk"], mvpInstructions: ["Mix", "Cook"])
    return RecipeTileView(recipe: sample)
        .padding()
}
