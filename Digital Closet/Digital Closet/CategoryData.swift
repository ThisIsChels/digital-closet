//
//  CategoryData.swift
//  Digital Closet
//
//  Created by Chelsey LaPointe on 4/17/25.
//

import Foundation

struct CategoryData {
    // Top‑level categories
    static let categories: [String] = [
        "Tops", "Bottoms", "Shoes", "Outerwear", "Accessories", "Dresses", "Other"
    ]

    // Sub‑categories keyed by category
    static let subcategoriesByCategory: [String: [String]] = [
        "Tops":       ["T‑shirts", "Blouses", "Sweaters", "Long Sleeve", "Tanks", "Other"],
        "Bottoms":    ["Jeans", "Shorts", "Skirts", "Sweatpants", "Leggings", "Other"],
        "Shoes":      ["Sneakers", "Boots", "Sandals", "Heels", "Other"],
        "Outerwear":  ["Jackets", "Coats", "Other"],
        "Accessories":["Hats", "Belts", "Scarves", "Necklaces", "Bracelets", "Rings", "Other"],
        "Dresses":    ["Mini", "Midi", "Maxi", "Gown", "Other"]
    ]
}
