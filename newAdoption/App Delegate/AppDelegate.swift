//
//  AppDelegate.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/11.
//

import UIKit
import Firebase
import OneSignal

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    var shouldNavigateToYoutube: Bool = false
    var isAppInBackground: Bool = false
    var Uploadimagecount = 0
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        initOneSignal(launchOptions: launchOptions)
  
        FirebaseApp.configure()
        
        // Assuming your app's initial VC is a splash screen or animation that lasts 2.3 seconds.
        // After that duration, you can check shouldNavigateToYoutube and act accordingly.
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.3) {
            if self.shouldNavigateToYoutube {
                self.navigateToYoutubeVideoViewController()
                self.shouldNavigateToYoutube = false
            }
        }
        return true
    }
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        isAppInBackground = true
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        isAppInBackground = false
    }
    
    func animationDidFinish() {
        if shouldNavigateToYoutube {
            navigateToYoutubeVideoViewController()
            shouldNavigateToYoutube = false
        }
    }
    
    static func processDeepLink(action: String, checkId: Int) {
        
    }
    
    func findTabBarController(from viewController: UIViewController?) -> UITabBarController? {
        print("Checking: \(type(of: viewController))")
        
        if let tabBarController = viewController as? UITabBarController {
            return tabBarController
        } else if let navigationController = viewController as? UINavigationController {
            return findTabBarController(from: navigationController.topViewController)
        } else if let presented = viewController?.presentedViewController {
            return findTabBarController(from: presented)
        } else if let childVCs = viewController?.children {
            for child in childVCs {
                if let tabBar = findTabBarController(from: child) {
                    return tabBar
                }
            }
        }
        return nil
    }


    func navigateToYoutubeVideoViewController() {
            
        var keyWindow: UIWindow?
            
        if #available(iOS 13.0, *) {
            keyWindow = UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap { $0.windows }
                .last { $0.isKeyWindow }
        } else {
            // Fallback on earlier versions
            keyWindow = self.window
        }

        if let tabBarController = findTabBarController(from: keyWindow?.rootViewController) {
            tabBarController.selectedIndex = 2

            if let navigationController = tabBarController.selectedViewController as? UINavigationController {
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                if let youtubeVC = storyboard.instantiateViewController(withIdentifier: "YoutubeVideoViewController") as? YoutubeVideoViewController {
                    navigationController.setViewControllers([youtubeVC], animated: false)
                }
            }
        } else {
            let additionalData = ["Error": "Cannot find UITabBarController."] // Replace with your actual error data
            NotificationHelper.handleNotification(additionalData, keyWindow?.rootViewController)
        }
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }

}

// MARK: - OneSignal

extension AppDelegate {
    
    private func initOneSignal(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        // OneSignal initialization
        OneSignal.initWithLaunchOptions(launchOptions)
        
        // Load OneSignalAppID from Secrets.plist
        if let path = Bundle.main.path(forResource: "Secrets", ofType: "plist"),
           let dict = NSDictionary(contentsOfFile: path) as? [String: AnyObject],
           let oneSignalAppId = dict["OneSignalAppID"] as? String {
            
            OneSignal.setAppId(oneSignalAppId)
            
            OneSignal.setNotificationOpenedHandler { (result) in
                print("Notification opened")

                if let payload = result.notification.additionalData {
                    print("Payload:", payload)

                    if let action = payload["key_content_meta_data_action"] as? String,
                       let checkIdString = payload["key_content_meta_data_check_id"] as? String,
                       let checkId = Int(checkIdString) {
                        AppDelegate.processDeepLink(action: action, checkId: checkId)
                    }

                    if let page = payload["page"] as? String, page == "youtubeVideo" {
                        if self.isAppInBackground {
                            self.shouldNavigateToYoutube = true
                        } else {
                            self.navigateToYoutubeVideoViewController()
                        }
                    }
                }
            }
            
            // For the inFocusDisplayType equivalent in newer SDK
            OneSignal.setNotificationWillShowInForegroundHandler { notification, completion in
                completion(notification)
            }
            
            // promptForPushNotifications will show the native iOS notification permission prompt.
            OneSignal.promptForPushNotifications(userResponse: { accepted in
                print("User accepted notifications: \(accepted)")
            })
            
        } else {
            print("Error: Couldn't retrieve OneSignalAppID from Secrets.plist.")
        }
    }
    
    // ... [其他的方法，如navigateToYoutubeVideoViewController]
}

