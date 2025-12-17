//
//  AppDelegate.swift
//  QQ
//

import UIKit

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        let rootController: UIViewController
        if let _ = AuthService.shared.currentUser {
            rootController = FriendsViewController()
        } else {
            rootController = LoginViewController()
        }
        let navigationController = UINavigationController(rootViewController: rootController)
        window?.rootViewController = navigationController
        window?.makeKeyAndVisible()
        return true
    }
}
