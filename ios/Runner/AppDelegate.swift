import Flutter
import UIKit
import GoogleMaps

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let filePath = Bundle.main.path(forResource: "Config", ofType: "xcconfig") {
      // NSLog("🔍 Chemin du fichier trouvé : \(filePath)")
      do {
        let contents = try String(contentsOfFile: filePath, encoding: .utf8)
        let lines = contents.components(separatedBy: .newlines)
        for line in lines {
          if line.contains("MAPS_API_KEY") {
            let parts = line.components(separatedBy: "=")
            if parts.count == 2 {
              let apiKey = parts[1].trimmingCharacters(in: .whitespaces)
              // NSLog("🔑 Clé API trouvée : \(apiKey)")
              GMSServices.provideAPIKey(apiKey)
              break
            }
          }
        }
      } catch {
        // NSLog("❌ Erreur lors de la lecture du fichier : \(error)")
      }
    } else {
      // NSLog("❌ Fichier Config.xcconfig non trouvé")
    }
    
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
