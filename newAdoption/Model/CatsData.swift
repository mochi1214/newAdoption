//
//  CatsData.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/24.
//

import Foundation

struct Pet: Codable {
    let url: String?
    let image: String?
    let name: String?
    let tag: String?
    let breed: String?
    let type: String?
    let gender: String?
    let size: String?
    let color: String?
    let age: String?
    let neutered: String?
    let location: String?
    let postingDate: String?

    enum CodingKeys: String, CodingKey {
        case url = "網址"
        case image = "照片"
        case name = "名字"
        case tag = "標籤"
        case breed = "品種"
        case type = "種類"
        case gender = "性別"
        case size = "體型"
        case color = "毛色"
        case age = "年紀"
        case neutered = "結紮"
        case location = "所在地"
        case postingDate = "刊登日期"
    }
}
