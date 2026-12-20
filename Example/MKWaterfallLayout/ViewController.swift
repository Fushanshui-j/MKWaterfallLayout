import UIKit
import SwiftUI

class ViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
    }
}

func mkExampleRootViewController() -> UIViewController {
    UIHostingController(rootView: Gallery())
}
