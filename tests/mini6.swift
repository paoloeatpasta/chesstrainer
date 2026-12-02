import SwiftUI
import Foundation

final class M: ObservableObject {
    @Published var board = Board.initial()
    init() { setvbuf(stdout, nil, _IONBF, 0); print("DIAG init M") }
}

func glyph(_ p: Int) -> String { ["", "♙", "♘", "♗", "♖", "♕", "♔"][p & 7] }

struct BoardV: View {
    @EnvironmentObject var m: M
    let light = Color(red: 0.94, green: 0.87, blue: 0.76)
    let dark = Color(red: 0.42, green: 0.33, blue: 0.24)
    var body: some View {
        let size: CGFloat = 560
        let cell = size / 8
        let squares = Array(0..<64)
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(Color.clear).frame(width: size, height: size)
                .contentShape(Rectangle())
                .onTapGesture { loc in print("DIAG tap") }
            ForEach(squares, id: \.self) { i in
                let f = i % 8, r = i / 8
                Rectangle().fill((f + r) % 2 == 0 ? light : dark)
                    .frame(width: cell, height: cell)
                    .position(x: CGFloat(f) * cell + cell / 2, y: CGFloat(7 - r) * cell + cell / 2)
            }
            ForEach(squares, id: \.self) { i in
                let f = i % 8, r = i / 8
                let p = m.board.sq[i]
                if p != 0 {
                    Text(glyph(p)).font(.system(size: cell * 0.72))
                        .shadow(color: .black, radius: 1)
                        .frame(width: cell, height: cell)
                        .position(x: CGFloat(f) * cell + cell / 2, y: CGFloat(7 - r) * cell + cell / 2)
                }
            }
        }
        .frame(width: size, height: size)
        .overlay(alignment: .bottom) {
            Text("thinking").padding(8).background(.ultraThinMaterial).cornerRadius(8)
        }
        .onAppear { print("DIAG boardView onAppear") }
    }
}

@main
struct Mini6App: App {
    @StateObject private var m = M()
    var body: some Scene {
        WindowGroup("Mini6") {
            HStack { BoardV().environmentObject(m) }
                .frame(minWidth: 700, minHeight: 600)
                .onAppear { print("DIAG root onAppear") }
        }
    }
}
