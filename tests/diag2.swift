import SwiftUI

@main
struct Diag2App: App {
    init() {
        setvbuf(stdout, nil, _IONBF, 0)
        print("DIAG2: init App")
    }
    var body: some Scene {
        WindowGroup("Diag2") {
            Text("diag2")
                .frame(width: 200, height: 100)
                .onAppear { print("DIAG2: onAppear vista") }
        }
    }
}
