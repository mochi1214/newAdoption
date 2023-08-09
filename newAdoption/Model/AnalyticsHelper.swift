//
//  AnalyticsHelper.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/9.
//

import Foundation

enum AnalyticsHelper {
    
    static func eventName(for title: String) -> String? {
        switch title {
        case "黑貓":
            return "click_blackCat"
        case "白貓":
            return "click_whiteCat"
        case "橘貓":
            return "click_orangeCat"
        case "虎斑貓":
            return "click_stripedCat"
        case "賓士貓":
            return "click_benzCat"
        case "三花貓":
            return "click_tricolorCat"
        case "玳瑁貓":
            return "click_tortoiseshellCat"
        case "幼貓":
            return "click_kitten"
        case "成貓":
            return "click_adultCat"
        case "公貓":
            return "click_maleCat"
        case "母貓":
            return "click_femaleCat"
        case "北部":
            return "click_north"
        case "中部":
            return "click_central"
        case "南部":
            return "click_south"
        default:
            return nil
        }
    }
}

