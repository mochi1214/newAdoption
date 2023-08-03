import UIKit

public protocol NibLoadable {
    static var nib: UINib { get }

    static var bundle: Bundle { get }

    static var nibName: String { get }
}

extension NibLoadable where Self: UIView {
    public static var nib: UINib {
        UINib(nibName: nibName, bundle: bundle)
    }

    public static var bundle: Bundle {
        Bundle(for: self)
    }

    public static var nibName: String {
        String(describing: self)
    }

    public static func fromNib() -> Self {
        let objects = nib.instantiate(withOwner: nil, options: nil)
        guard let view = objects.first as? Self else {
            fatalError("The nib \(nib) expected its root view to be of type \(self)")
        }
        return view
    }
}