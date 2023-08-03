//
//  CatsData2.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/27.
//

import Foundation

struct Cat: Codable {
    let id: Int?
    let name: String?
    let species: String?
    let type: String?
    let gender: String?
    let size: String?
    let coatColor: String?
    let age: String?
    let sterilization: String?
    let address: String?
    let url: String?
    let imageUrl: String?
    let location: String?
    let details: String?

    enum CodingKeys: String, CodingKey {
        case id = "id"
        case name = "name"
        case species = "species"
        case type = "type"
        case gender = "gender"
        case size = "size"
        case coatColor = "coat_color"
        case age = "age"
        case sterilization = "sterilization"
        case address = "address"
        case url = "url"
        case imageUrl = "image_url"
        case location = "location"
        case details = "details"
    }
}
