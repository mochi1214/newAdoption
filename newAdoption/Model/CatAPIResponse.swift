//
//  CatAPIResponse.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/8.
//

import Foundation

public struct matchInfo: Codable {
    let address: String
    let age: String
    let cat_color: String
    let details: String
    let gender: String
    let id: Int
    let image_name: String
    let image_url: String
    let location: String
    let name: String
    let size: String
    let species: String
    let sterilization: String
    let type: String
    let url: String
}
