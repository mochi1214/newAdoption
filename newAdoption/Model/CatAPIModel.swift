//
//  CatAPIModel.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/31.
//

import Foundation

struct CatModel: Codable {
    let address: String
    let age: String
    let coatColor: String
    let details: String
    let gender: String
    let id: Int
    let imageUrl: String
    let location: String
    let name: String
    let size: String
    let species: String?
    let sterilization: String
    let type: String
    let url: String
    
    enum CodingKeys: String, CodingKey {
        case address, age, details, gender, id, location, name, size, species, sterilization, type, url
        case coatColor = "coat_color"
        case imageUrl = "image_url"
    }
}
