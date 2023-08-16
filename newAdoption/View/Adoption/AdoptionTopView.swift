//
//  AdoptionTopView.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/11.
//

import UIKit
import Kingfisher

protocol AdoptionTopViewDelegate: AnyObject {
    func adoptionTopViewDidTapImage(_ adoptionTopView: AdoptionTopView, link: String)
}

class AdoptionTopView: UIView{
    
    weak var delegate: AdoptionTopViewDelegate?
    
    var tableView = UITableView()
    private var scrollView: UIScrollView!
    private var pageControl: UIPageControl!
    private var images: [UIImage] = []
    private var timer: Timer?
    private var webLinks: [String] = []
    
    override init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        fetchAndSetImages()
    }
    
    func fetchAndSetImages() {
        APIService.shared.getCatsAPI { (cats, error) in
            if let error = error {
                print("Error fetching cats: \(error)")
                self.fetchLocalCatsData()
            } else if let cats = cats {
                DispatchQueue.main.async {
                    self.setImages(with: cats)
                }
            }
        }
    }

    func fetchLocalCatsData() {
        guard let url = Bundle.main.url(forResource: "CatsData2", withExtension: "json") else {
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let cats = try JSONDecoder().decode([Cat].self, from: data)
            DispatchQueue.main.async {
                self.setImages(with: cats)
            }
        } catch {
            print("Error: \(error)")
        }
    }
    
    struct ImageLink {
        let image: UIImage
        let link: String
    }
    
    func setImages(with cats: [Cat]) {
        
        // 取得所有貓的計數
        let catTypes = ["黑貓", "白貓", "橘貓", "虎斑貓", "黑白貓", "三花貓", "玳瑁貓"]
        var catCounts: [String: Int] = [:]
        for catType in catTypes {
            let count = UserDefaults.standard.integer(forKey: catType)
            catCounts[catType] = count
        }
        
        // 印出各類型的貓及其計數
//        for (catType, count) in catCounts {
//            print("\(catType): \(count) 次")
//        }
        
        let mostCountedCat = catCounts.max { a, b in a.value < b.value }?.key

        var selectedCats: [Cat]
        if let mostCounted = mostCountedCat {
            selectedCats = Array(cats.filter { $0.species == mostCounted }.shuffled().prefix(5))
        } else {
            selectedCats = Array(cats.shuffled().prefix(5))
        }

        var imageLinks: [ImageLink] = []

        let placeholderImage = UIImage(named: "defaultCat")!
        let placeholderLink = "placeholder"
        for _ in selectedCats {
            imageLinks.append(ImageLink(image: placeholderImage, link: placeholderLink))
        }
        
        self.images = imageLinks.map { $0.image }

        for (index, cat) in selectedCats.enumerated() {
            guard let imageUrl = cat.imageUrl, let url = URL(string: imageUrl) else {
                continue
            }

            KingfisherManager.shared.retrieveImage(with: url) { result in
                switch result {
                case .success(let value):
                    DispatchQueue.main.async {
                        let updatedImageLink = ImageLink(image: value.image, link: cat.url ?? placeholderLink)
                        imageLinks[index] = updatedImageLink
                        self.images = imageLinks.map { $0.image }
                        self.webLinks = imageLinks.map { $0.link }
                        self.setupScrollView()
                        self.setupPageControl()
                    }
                case .failure(let error):
                    print(error)
                }
            }
        }
    }

    private func setupScrollView() {
        timer?.invalidate()
        scrollView = UIScrollView(frame: self.bounds)

        scrollView.isPagingEnabled = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.delegate = self

        let containerViewWidth = self.bounds.width
        let containerViewHeight = self.bounds.height

        scrollView.contentSize = CGSize(width: containerViewWidth * CGFloat(images.count), height: containerViewHeight)

        for i in 0..<images.count {
            let containerView = UIView(frame: CGRect(x: containerViewWidth * CGFloat(i), y: 0, width: containerViewWidth, height: containerViewHeight))

            let imageView = UIImageView()
            imageView.image = images[i]
            imageView.contentMode = .scaleAspectFill
            imageView.clipsToBounds = true
            imageView.layer.cornerRadius = 10
            imageView.frame = containerView.bounds
            imageView.backgroundColor = images[i] == UIImage(named: "defaultCat") ? .gray : .clear

            imageView.isUserInteractionEnabled = true
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(imageTapped(_:)))
            imageView.addGestureRecognizer(tapGesture)

            containerView.addSubview(imageView)
            scrollView.addSubview(containerView)
        }

        self.addSubview(scrollView)

        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] timer in
            guard let self = self else { return }

            var nextPage = self.pageControl.currentPage + 1
            if nextPage >= self.images.count {
                nextPage = 0
            }

            let offset = CGPoint(x: CGFloat(nextPage) * self.scrollView.frame.width, y: 0)
            self.scrollView.setContentOffset(offset, animated: true)
        }
    }

    
    @objc private func imageTapped(_ gesture: UITapGestureRecognizer) {
        
        let imageIndex = pageControl.currentPage 
        let linkIndex = imageIndex
        
        guard linkIndex >= 0 && linkIndex < webLinks.count else {
            return
        }

        let link = webLinks[linkIndex]
        
        delegate?.adoptionTopViewDidTapImage(self, link: link)
    }

    private func setupPageControl() {
        let pageControlHeight: CGFloat = 50
        let yPosition = scrollView.frame.origin.y + scrollView.bounds.height - pageControlHeight
        pageControl = UIPageControl(frame: CGRect(x: 0, y: yPosition, width: scrollView.frame.width, height: pageControlHeight))
        pageControl.numberOfPages = images.count
        pageControl.currentPage = 0
        pageControl.pageIndicatorTintColor = .lightGray
        pageControl.currentPageIndicatorTintColor = .white
        pageControl.isUserInteractionEnabled = false
        self.addSubview(pageControl)
    }

}

extension AdoptionTopView: UIScrollViewDelegate {
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let pageIndex = round(scrollView.contentOffset.x/frame.width)
        pageControl.currentPage = Int(pageIndex)
    }

    
    // 當用戶開始手動滾動時，暫停定時器
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        timer?.invalidate()
    }
    
    // 當用戶停止手動滾動時，重新啟動定時器
    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        timer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { [weak self] timer in
            guard let self = self else { return }

            var nextPage = self.pageControl.currentPage + 1
            if nextPage == self.images.count {
                nextPage = 0
            }

            let offset = CGPoint(x: CGFloat(nextPage) * self.scrollView.frame.width, y: 0)
            self.scrollView.setContentOffset(offset, animated: true)
        }
    }
}
