//
//  YoutubeVideoTableViewCell.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/8/3.
//

import UIKit

class YoutubeVideoTableViewCell: UITableViewCell {
    
    @IBOutlet weak var videoImageView: UIImageView!
    @IBOutlet weak var videoNameLabel: UILabel!
    @IBOutlet weak var dateTimeLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        videoImageView.contentMode = .scaleToFill
        videoNameLabel.font = UIFont.systemFont(ofSize: 14)
        dateTimeLabel.font = UIFont.systemFont(ofSize: 14)
    }
    
}
