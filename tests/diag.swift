import SwiftUI
import Foundation

@main
struct DiagApp: App {
    init() {
        setvbuf(stdout, nil, _IONBF, 0)
        print("DIAG: init App chiamato")
    }
    var body: some Scene {
        WindowGroup("Diag") {
            VStack {
                Text("Diag running")
                Button("ping") { print("DIAG: click") }
            }
            .frame(width: 300, height: 200)
            .onAppear { print("DIAG: onAppear") }
        }
    }
}
