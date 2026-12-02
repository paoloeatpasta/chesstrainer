import SwiftUI
import Foundation

@main
struct MiniApp: App {
    @StateObject private var game = GameModel()
    var body: some Scene {
        WindowGroup("Mini") {
            ContentView().environmentObject(game).frame(minWidth: 400, minHeight: 300)
        }
    }
}

final class GameModel: ObservableObject {
    let engine = Engine()
    init() {
        setvbuf(stdout, nil, _IONBF, 0)
        print("DIAG GameModel init")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            self?.engine.start()
            print("DIAG engine start done")
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var game: GameModel
    var body: some View {
        VStack {
            Text("Mini Chess Trainer")
                .onAppear { print("DIAG ContentView onAppear") }
            Button("Nuova partita") { print("DIAG click") }
        }
    }
}
