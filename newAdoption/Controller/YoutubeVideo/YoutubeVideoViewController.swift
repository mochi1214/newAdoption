//
//  YoutubeVideoViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/8/3.
//

import UIKit

class YoutubeVideoViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var tableView: UITableView!
    var videoItems: [(String, String, String, String)] = [] {
        didSet {
            tableView.reloadData()
        }
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        self.title = "寵物影片"
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UINib(nibName: "YoutubeVideoTableViewCell", bundle: nil), forCellReuseIdentifier: "YoutubeVideoTableViewCell")

        APIService.shared.getUploadsPlaylistId(forUsername: "g8046000") { playlistId in
            if let playlistId = playlistId {
                self.loadVideos(forPlaylistId: playlistId)
            }
        }
    }
    
    func loadVideos(forPlaylistId playlistId: String, pageToken: String? = nil) {
        APIService.shared.getVideos(forPlaylistId: playlistId, pageToken: pageToken) { nextPageToken, newVideoItems in
            DispatchQueue.main.async {
                self.videoItems.append(contentsOf: newVideoItems)
                if let nextPageToken = nextPageToken {
                    self.loadVideos(forPlaylistId: playlistId, pageToken: nextPageToken)
                }
            }
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return videoItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "YoutubeVideoTableViewCell", for: indexPath) as? YoutubeVideoTableViewCell else { return UITableViewCell() }

        let videoItem = videoItems[indexPath.row]

        cell.videoNameLabel.text = videoItem.1

        // 轉換日期
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        if let date = dateFormatter.date(from: videoItem.2) {
            dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
            cell.dateTimeLabel.text = dateFormatter.string(from: date)
        }

        if let url = URL(string: videoItem.3) {
            URLSession.shared.dataTask(with: url) { (data, response, error) in
                if let data = data {
                    DispatchQueue.main.async {
                        cell.videoImageView.image = UIImage(data: data)
                    }
                }
            }.resume()
        }

        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let videoItem = videoItems[indexPath.row]
        let videoId = videoItem.0

        if let webVC = UIStoryboard(name: "WKWebView", bundle: nil).instantiateViewController(identifier: "WKWebViewController") as? WKWebViewController {
            webVC.urlString = "https://www.youtube.com/embed/\(videoId)?rel=0&modestbranding=1"
            webVC.title = "影片播放"
            navigationController?.pushViewController(webVC, animated: true)
        }
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }
}

