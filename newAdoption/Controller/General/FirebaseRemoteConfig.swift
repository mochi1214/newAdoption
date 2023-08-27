//
//  FirebaseRemoteConfig.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/27.
//

import FirebaseRemoteConfig

class FirebaseRemoteConfig {
    static let shared = FirebaseRemoteConfig()
    private var remoteConfig: RemoteConfig
    
    private init() {
        self.remoteConfig = RemoteConfig.remoteConfig()
        
        let defaults: [String: NSObject] = [
            "change_AdoptionView_title": "精選" as NSObject,
            "change_catColorButton_title": "花色" as NSObject
            // 其他預設值...
        ]
        remoteConfig.setDefaults(defaults)
        
        let setting = RemoteConfigSettings()
        setting.minimumFetchInterval = 0
        remoteConfig.configSettings = setting
    }
    
    // 使用 key 參數來自定義要獲取的遠程配置值
    func fetchRemoteValues(for key: String, completion: @escaping (String?) -> Void) {
        self.remoteConfig.fetch(withExpirationDuration: 0) { status, error in
            if status == .success, error == nil {
                self.remoteConfig.activate { changed, error in
                    guard error == nil else {
                        print("Error activating config: \(error!.localizedDescription)")
                        completion(nil)
                        return
                    }
                    let value = self.remoteConfig.configValue(forKey: key).stringValue
                    print("Fetched: \(value ?? "")")
                    completion(value)
                }
            } else {
                print("Failed to fetch remote config: \(error?.localizedDescription ?? "")")
                completion(nil)
            }
        }
    }
}


