import SwiftUI
import WebKit

@main
struct MultiVerseApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

struct Slot: Identifiable, Codable, Hashable {
    var id = UUID()
    var name: String
}

final class SlotStore: ObservableObject {
    @Published var slots: [Slot] = [] { didSet { save() } }
    init() {
        if let d = UserDefaults.standard.data(forKey: "slots"),
           let v = try? JSONDecoder().decode([Slot].self, from: d), !v.isEmpty {
            slots = v
        } else {
            slots = (1...20).map { Slot(name: "Slot \($0)") }
            save()
        }
    }
    private func save() {
        if let d = try? JSONEncoder().encode(slots) { UserDefaults.standard.set(d, forKey: "slots") }
    }
}

struct Hub: Identifiable {
    let id = UUID(); let name: String; let icon: String; let url: String
}

let hubs = [
    Hub(name: "Muse", icon: "sparkles", url: "https://muse.ai"),
    Hub(name: "PR.SOCIAL", icon: "person.2.fill", url: "https://pr.social"),
    Hub(name: "ChatGPT", icon: "bubble.left.and.bubble.right.fill", url: "https://chatgpt.com"),
    Hub(name: "Grok", icon: "bolt.fill", url: "https://grok.com"),
    Hub(name: "YouTube", icon: "play.rectangle.fill", url: "https://youtube.com"),
    Hub(name: "Facebook", icon: "f.square.fill", url: "https://facebook.com"),
    Hub(name: "Chrome", icon: "globe", url: "https://google.com"),
]

struct ContentView: View {
    @StateObject private var store = SlotStore()
    @AppStorage("pin") private var pin = ""
    @State private var unlocked = false
    @State private var pinInput = ""

    var body: some View {
        Group {
            if !pin.isEmpty && !unlocked {
                VStack(spacing: 16) {
                    Image(systemName: "lock.fill").font(.largeTitle)
                    Text("Masukkan PIN").font(.headline)
                    SecureField("PIN", text: $pinInput)
                        .keyboardType(.numberPad).multilineTextAlignment(.center)
                        .frame(width: 160).textFieldStyle(.roundedBorder)
                    Button("Buka") { if pinInput == pin { unlocked = true } }
                }
            } else {
                mainView
            }
        }
    }

    var mainView: some View {
        NavigationStack {
            List {
                Section("20 Ruang Akun Muse") {
                    ForEach(store.slots) { slot in
                        NavigationLink(value: slot) {
                            Label(slot.name, systemImage: "person.crop.circle.fill")
                        }
                    }
                }
                Section("Hub Aplikasi") {
                    ForEach(hubs) { hub in
                        NavigationLink {
                            WebPage(url: hub.url, storeID: nil).navigationTitle(hub.name)
                        } label: { Label(hub.name, systemImage: hub.icon) }
                    }
                }
                Section("Keamanan") {
                    SecureField("PIN aplikasi (kosongkan = mati)", text: $pin)
                        .keyboardType(.numberPad)
                }
            }
            .navigationTitle("MultiVerse")
            .navigationDestination(for: Slot.self) { slot in
                WebPage(url: "https://muse.ai", storeID: slot.id)
                    .navigationTitle(slot.name).navigationBarTitleDisplayMode(.inline)
            }
        }
    }
}

struct WebPage: UIViewRepresentable {
    let url: String
    let storeID: UUID?
    func makeUIView(context: Context) -> WKWebView {
        let config = WKWebViewConfiguration()
        if let storeID, #available(iOS 17.0, *) {
            config.websiteDataStore = WKWebsiteDataStore(forIdentifier: storeID)
        }
        let web = WKWebView(frame: .zero, configuration: config)
        web.allowsBackForwardNavigationGestures = true
        web.load(URLRequest(url: URL(string: url)!))
        return web
    }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
