//
//  APIService.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/31.
//

import UIKit
import Foundation

class APIService {
    
    static let shared = APIService()
    var apiKey = Credentials.APIkey
    
    func getUploadsPlaylistId(forUsername username: String, completion: @escaping (String?) -> Void) {
        let urlString = "https://www.googleapis.com/youtube/v3/channels?part=contentDetails&forUsername=\(username)&key=\(apiKey)"

        guard let url = URL(string: urlString) else {
            return
        }
        
        var request = URLRequest(url: url)
        let bundleId = Bundle.main.bundleIdentifier!
        let userAgent = "AppName/\(bundleId)"
        request.setValue(userAgent, forHTTPHeaderField: "User-Agent")

        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            if let error = error {
                print("Error: \(error)")
                completion(nil)
            } else if let data = data {
                do {
                    if let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let items = jsonObject["items"] as? [[String: Any]],
                       let firstItem = items.first,
                       let contentDetails = firstItem["contentDetails"] as? [String: Any],
                       let relatedPlaylists = contentDetails["relatedPlaylists"] as? [String: Any],
                       let uploadsId = relatedPlaylists["uploads"] as? String {
                        completion(uploadsId)
                    }
                } catch {
                    print("Error: \(error)")
                    completion(nil)
                }
            }
        }
        task.resume()
    }
    
    func getVideos(forPlaylistId playlistId: String, pageToken: String? = nil, completion: @escaping (String?, [(String, String, String, String)]) -> Void) {
        var urlString = "https://www.googleapis.com/youtube/v3/playlistItems?part=snippet%2CcontentDetails&maxResults=50&playlistId=\(playlistId)&key=\(apiKey)"

        if let token = pageToken {
            urlString.append("&pageToken=\(token)")
        }

        guard let url = URL(string: urlString) else {
            return
        }

        let task = URLSession.shared.dataTask(with: url) { (data, response, error) in
            if let error = error {
                print("Error: \(error)")
            } else if let data = data {
                do {
                    if let jsonObject = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                       let items = jsonObject["items"] as? [[String: Any]] {
                        var videoItems: [(String, String, String, String)] = []
                        for item in items {
                            if let snippet = item["snippet"] as? [String: Any],
                               let title = snippet["title"] as? String,
                               let publishedAt = snippet["publishedAt"] as? String,
                               let thumbnails = snippet["thumbnails"] as? [String: Any],
                               let defaultThumbnail = thumbnails["default"] as? [String: Any],
                               let thumbnailUrl = defaultThumbnail["url"] as? String,
                               let contentDetails = item["contentDetails"] as? [String: Any],
                               let videoId = contentDetails["videoId"] as? String {
                                videoItems.append((videoId, title, publishedAt, thumbnailUrl))
                            }
                        }
                        let nextPageToken = jsonObject["nextPageToken"] as? String
                        completion(nextPageToken, videoItems)
                    }
                } catch {
                    print("Error: \(error)")
                }
            }
        }
        task.resume()
    }

    // 取得資料庫的貓咪資料
    func getCatsAPI(completion: @escaping ([Cat]?, Error?) -> Void) {
        let url = URL(string: "http://example.invalid:8080/api/data")!
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = 5
        let session = URLSession(configuration: sessionConfig)
        
        let task = session.dataTask(with: url) { (data, response, error) in
            if let error = error {
                completion(nil, error)
            } else if let data = data {
                do {
                    let decoder = JSONDecoder()
                    let cats = try decoder.decode([Cat].self, from: data)
                    completion(cats, nil)
                } catch {
                    completion(nil, error)
                }
            }
        }
        task.resume()
    }

    // 辨識貓咪類型
    func fetchCatPrediction(with image: UIImage, completion: @escaping (String?) -> Void) {
        guard let url = URL(string: "http://example.invalid:5000/predict") else {
            completion(nil)
            return
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        
        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        
        guard let imageData = image.jpegData(compressionQuality: 0.9) else {
            print("Error: Could not get jpeg data from image")
            completion(nil)
            return
        }
        
        var body = Data()
        body.append("\r\n--\(boundary)\r\n".data(using: .utf8)!)
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpg\"\r\n".data(using: .utf8)!)
        body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
        body.append(imageData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

        request.httpBody = body
        
        let sessionConfig = URLSessionConfiguration.default
        sessionConfig.timeoutIntervalForRequest = 10
        let session = URLSession(configuration: sessionConfig)

        let task = session.dataTask(with: request) { (data, response, error) in
            if let error = error {
                print("Error: \(error)")
                completion(nil)
                return
            }
            
            guard let data = data, let result = String(data: data, encoding: .utf8) else {
                completion(nil)
                return
            }
            
            if let decodedData = result.data(using: .utf8),
               let decodedString = try? JSONDecoder().decode(String.self, from: decodedData) {
                completion(decodedString)
            } else {
                completion(result)
            }
        }
        task.resume()
    }

    
    // 上傳貓咪的圖片，AI模型與資料庫匹配出最符合的3筆資料
    func uploadImage(_ image: UIImage, completion: @escaping ([matchInfo]?, Error?) -> Void) {
        guard let url = URL(string: "http://example.invalid:5001/get_similar_images") else {
                completion(nil, NSError(domain: "", code: 400, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"]))
                return
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            
            let boundary = UUID().uuidString
            let config = URLSessionConfiguration.default
            let session = URLSession(configuration: config)
            
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            
            let imageData = image.jpegData(compressionQuality: 1.0)
            if imageData == nil {
                completion(nil, NSError(domain: "", code: 401, userInfo: [NSLocalizedDescriptionKey: "Image Data is nil"]))
                return
            }
            
            var body = Data()
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"image.jpeg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData!)
            body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
            
            request.httpBody = body
            
            let task = session.dataTask(with: request) { data, response, error in
                guard let data = data, error == nil else {
                    completion(nil, error)
                    return
                }
                
                do {
                    let decodedData = try JSONDecoder().decode([matchInfo].self, from: data)
                    completion(decodedData, nil)
                } catch let jsonError {
                    print("Error decoding JSON: \(jsonError)")
                    completion(nil, jsonError)
                }
            }
        task.resume()
    }
    
    // 將user資料寫入資料庫
        
    func sendData(userData: [String: Any], completion: @escaping (Bool, Error?) -> Void) {
        guard let url = URL(string: "http://example.invalid:5000/api/userdata") else {
            completion(false, nil)
            return
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: userData, options: [])
        
        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            guard error == nil else {
                completion(false, error)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 200 {
                    completion(true, nil)
                } else {
                    if let data = data, let backendError = String(data: data, encoding: .utf8) {
                        print("Backend error: \(backendError)")
                    }
                    completion(false, nil)
                }
            } else {
                completion(false, nil)
            }
        }
        task.resume()
    }

    // 將user想領養的貓咪資訊寫入資料庫
    func postUserAdoption(with data: [String: Any], completion: @escaping (Result<String, Error>) -> Void) {
        guard let url = URL(string: "http://example.invalid/api/user_adoptions") else { return }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: data, options: [])

        let task = URLSession.shared.dataTask(with: request) { (data, response, error) in
            if let error = error {
                completion(.failure(error))
                return
            }
            if let data = data, let jsonObject = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any], let message = jsonObject["message"] as? String {
                completion(.success(message))
            } else {
                completion(.failure(NSError(domain: "Invalid Data", code: 999, userInfo: nil)))
            }
        }
        task.resume()
    }

}

extension APIService {
    func readYoutubeAPIKey() -> String? {
        guard let plistPath = Bundle.main.path(forResource: "Config", ofType: "plist") else {
            print("*** Get Bundle Config Error")
            return nil
        }
        guard let plistaData = FileManager.default.contents(atPath: plistPath) else {
            print("*** Get Plist data error")
            return nil
        }
        
        do {
            let plistDictionary = try PropertyListSerialization.propertyList(from: plistaData, format: nil) as? [String: Any]
            if let apiKey = plistDictionary?["youtubeAPIKey"] as? String {
                return apiKey
            } else {
                return nil
            }
        } catch {
            print("Error reading Config.plist: \(error)")
            return nil
        }
    }
}


