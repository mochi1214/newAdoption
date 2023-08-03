//
//  WKWebViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/12.
//

import UIKit
import WebKit

class WKWebViewController: UIViewController {

    @IBOutlet weak var webView: WKWebView!
    @IBOutlet weak var backButton: UIBarButtonItem!
    
    var urlString: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        if let urlString = urlString {
            if let url = URL(string: urlString) {
                webView.load(URLRequest(url: url))
            }
            else if let encodedUrlString = urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                  let url = URL(string: encodedUrlString) {
                webView.load(URLRequest(url: url))
            }
        }
    }
    
    @IBAction func backAction(_ sender: UIBarButtonItem) {
        self.navigationController?.popViewController(animated: true)
    }
}

