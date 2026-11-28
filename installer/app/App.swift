// TahoeGlass27 management app.
import SwiftUI

@main
struct TahoeGlass27App: App {
    @State private var store = Store()

    var body: some Scene {
        Window("TahoeGlass27", id: "main") {
            ContentView()
                .environment(store)
                .frame(minWidth: 460, minHeight: 480)
                .onAppear { store.refresh() }
        }
        .defaultSize(width: 520, height: 640)
    }
}
