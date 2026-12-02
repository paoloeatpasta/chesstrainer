import SwiftUI
import Foundation

final class M: ObservableObject {
    let engine = Engine()
    init() {
        setvbuf(stdout, nil, _IONBF, 0)
        print("DIAG init M")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            print("DIAG prima start")
            self?.engine.start()
            print("DIAG dopo start")
        }
    }
}

struct BigView: View {
    @EnvironmentObject var m: M
    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0..<64, id: \.self) { i in
                    Rectangle().fill(Color.gray).frame(width: 20, height: 20)
                        .position(x: CGFloat(i % 8) * 20, y: CGFloat(i / 8) * 20)
                }
                VStack {
                    Picker("Elo", selection: .constant(1500)) {
                        ForEach([1320, 1500, 2800], id: \.self) { Text("\($0)") }
                    }
                    .pickerStyle(.menu)
                    Button("Nuova partita") {}
                    ScrollView { Text("1. e4 e5").frame(maxWidth: .infinity, alignment: .leading) }
                }
                .padding()
            }
        }
    }
}

@main
struct Mini3App: App {
    @StateObject private var m = M()
    var body: some Scene {
        WindowGroup("Mini3") {
            BigView().environmentObject(m).frame(minWidth: 600, minHeight: 400)
                .onAppear { print("DIAG onAppear") }
        }
    }
}
