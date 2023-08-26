//
//  NotificationHelper.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/26.
//

import Foundation
import UIKit

class NotificationHelper {
    
    static func handleNotification(_ result: [AnyHashable: Any]?, _ viewController: UIViewController?) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let youtubeVC = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as? YoutubeVideoViewController {
            viewController?.present(youtubeVC, animated: true, completion: nil)
        }
    }

}
