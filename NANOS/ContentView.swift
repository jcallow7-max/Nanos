import SwiftUI

struct ContentView: View {
    @AppStorage("nanos.theme") private var savedTheme = NanosTheme.graphite.rawValue

    @State private var screen: PlayerScreen = .mainMenu
    @State private var screenHistory: [PlayerScreen] = []
    @State private var selectedIndex = 0
    @State private var trackIndex = 0
    @State private var isPlaying = true
    @State private var volume = 0.65

    private let tracks = [
        Track(title: "Untitled Demo", artist: "Blackson Pollock"),
        Track(title: "Local File 02", artist: "Blackson Pollock")
    ]

    private var theme: NanosTheme {
        NanosTheme(rawValue: savedTheme) ?? .graphite
    }

    private var currentTrack: Track {
        tracks[trackIndex]
    }

    private var menuItems: [String] {
        switch screen {
        case .mainMenu:
            return ["Music", "Now Playing", "Appearance"]
        case .musicMenu:
            return ["Songs", "Artists", "Albums", "Playlists"]
        case .appearance:
            return NanosTheme.allCases.map(\.rawValue)
        case .nowPlaying:
            return []
        }
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                theme.bodyColor
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    displayPanel
                        .frame(height: proxy.size.height * 0.47)
                        .padding(.horizontal, 16)
                        .padding(.top, 12)

                    Spacer(minLength: 12)

                    ClickWheel(
                        bodyColor: theme.bodyColor,
                        isPlaying: isPlaying,
                        onRotate: rotateWheel,
                        onMenu: goBack,
                        onSelect: activateSelection,
                        onPrevious: previousTrack,
                        onNext: nextTrack,
                        onPlayPause: { isPlaying.toggle() }
                    )
                    .frame(
                        width: min(proxy.size.width * 0.76, 310),
                        height: min(proxy.size.width * 0.76, 310)
                    )
                    .padding(.bottom, 24)
                }
            }
        }
        .preferredColorScheme(.light)
        .animation(.easeInOut(duration: 0.18), value: screen)
        .animation(.easeInOut(duration: 0.18), value: savedTheme)
    }

    private var displayPanel: some View {
        VStack(spacing: 0) {
            HStack {
                Text(screen.title)
                    .font(.system(size: 16, weight: .bold))

                Spacer()

                Text(isPlaying ? "▶" : "Ⅱ")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 14)
            .frame(height: 38)
            .background(Color(white: 0.92))

            Divider()

            Group {
                switch screen {
                case .nowPlaying:
                    nowPlayingView
                case .appearance:
                    appearanceView
                case .mainMenu, .musicMenu:
                    menuView
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(white: 0.98))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.black.opacity(0.16), lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.18), radius: 8, y: 3)
    }

    private var menuView: some View {
        VStack(spacing: 0) {
            ForEach(Array(menuItems.enumerated()), id: \.offset) { index, item in
                menuRow(title: item, index: index)
            }

            Spacer(minLength: 0)

            Text("Turn wheel • Press center")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)
        }
        .padding(.top, 8)
    }

    private var appearanceView: some View {
        VStack(spacing: 0) {
            ForEach(Array(NanosTheme.allCases.enumerated()), id: \.offset) { index, option in
                HStack(spacing: 10) {
                    Circle()
                        .fill(option.bodyColor)
                        .frame(width: 18, height: 18)
                        .overlay {
                            Circle().stroke(Color.black.opacity(0.18), lineWidth: 1)
                        }

                    Text(option.rawValue)
                        .font(.system(size: 16, weight: index == selectedIndex ? .semibold : .regular))

                    Spacer()

                    if savedTheme == option.rawValue {
                        Image(systemName: "checkmark")
                            .font(.system(size: 13, weight: .bold))
                    }
                }
                .foregroundStyle(index == selectedIndex ? Color.white : Color.primary)
                .padding(.horizontal, 14)
                .frame(height: 42)
                .background(index == selectedIndex ? theme.highlightColor : Color.clear)
            }

            Spacer(minLength: 0)

            Text("Press center to apply")
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.secondary)
                .padding(.bottom, 10)
        }
        .padding(.top, 8)
    }

    private var nowPlayingView: some View {
        VStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [theme.highlightColor, theme.bodyColor],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 118, height: 118)
                .overlay {
                    Image(systemName: "music.note")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundStyle(.white.opacity(0.9))
                }

            Text(currentTrack.title)
                .font(.system(size: 18, weight: .bold))
                .lineLimit(1)

            Text(currentTrack.artist)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.secondary)

            ProgressView(value: 0.34)
                .tint(theme.highlightColor)
                .padding(.horizontal, 24)

            HStack {
                Text("Volume")
                Spacer()
                Text("\(Int(volume * 100))%")
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.secondary)
            .padding(.horizontal, 24)
        }
        .padding(.vertical, 12)
    }

    private func menuRow(title: String, index: Int) -> some View {
        HStack {
            Text(title)
                .font(.system(size: 17, weight: index == selectedIndex ? .semibold : .regular))

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
        }
        .foregroundStyle(index == selectedIndex ? Color.white : Color.primary)
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(index == selectedIndex ? theme.highlightColor : Color.clear)
    }

    private func rotateWheel(_ direction: Int) {
        if screen == .nowPlaying {
            volume = min(max(volume + (direction > 0 ? 0.05 : -0.05), 0), 1)
            return
        }

        guard !menuItems.isEmpty else { return }
        selectedIndex = (selectedIndex + direction + menuItems.count) % menuItems.count
    }

    private func activateSelection() {
        switch screen {
        case .mainMenu:
            switch selectedIndex {
            case 0: open(.musicMenu)
            case 1: open(.nowPlaying)
            default: open(.appearance)
            }
        case .musicMenu:
            open(.nowPlaying)
        case .appearance:
            savedTheme = NanosTheme.allCases[selectedIndex].rawValue
        case .nowPlaying:
            isPlaying.toggle()
        }
    }

    private func open(_ destination: PlayerScreen) {
        screenHistory.append(screen)
        screen = destination
        selectedIndex = 0
    }

    private func goBack() {
        if let previous = screenHistory.popLast() {
            screen = previous
        } else {
            screen = .mainMenu
        }
        selectedIndex = 0
    }

    private func previousTrack() {
        trackIndex = (trackIndex - 1 + tracks.count) % tracks.count
        screen = .nowPlaying
    }

    private func nextTrack() {
        trackIndex = (trackIndex + 1) % tracks.count
        screen = .nowPlaying
    }
}

private struct ClickWheel: View {
    let bodyColor: Color
    let isPlaying: Bool
    let onRotate: (Int) -> Void
    let onMenu: () -> Void
    let onSelect: () -> Void
    let onPrevious: () -> Void
    let onNext: () -> Void
    let onPlayPause: () -> Void

    @State private var lastAngle: Double?
    @State private var accumulatedRotation = 0.0

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)

            ZStack {
                Circle()
                    .fill(Color.white.opacity(0.94))
                    .shadow(color: .black.opacity(0.22), radius: 10, y: 5)

                Circle()
                    .fill(Color.clear)
                    .contentShape(Circle())
                    .gesture(rotationGesture(in: size))

                Button(action: onMenu) {
                    Text("MENU")
                        .font(.system(size: size * 0.055, weight: .bold))
                        .foregroundStyle(Color.gray)
                }
                .offset(y: -size * 0.34)

                Button(action: onPrevious) {
                    Image(systemName: "backward.end.fill")
                        .font(.system(size: size * 0.065, weight: .bold))
                        .foregroundStyle(Color.gray)
                }
                .offset(x: -size * 0.35)

                Button(action: onNext) {
                    Image(systemName: "forward.end.fill")
                        .font(.system(size: size * 0.065, weight: .bold))
                        .foregroundStyle(Color.gray)
                }
                .offset(x: size * 0.35)

                Button(action: onPlayPause) {
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: size * 0.065, weight: .bold))
                        .foregroundStyle(Color.gray)
                }
                .offset(y: size * 0.34)

                Button(action: onSelect) {
                    Circle()
                        .fill(bodyColor)
                        .overlay {
                            Circle().stroke(Color.black.opacity(0.12), lineWidth: 1)
                        }
                }
                .frame(width: size * 0.42, height: size * 0.42)
                .accessibilityLabel("Select")
            }
            .frame(width: size, height: size)
            .position(x: proxy.size.width / 2, y: proxy.size.height / 2)
            .buttonStyle(.plain)
        }
    }

    private func rotationGesture(in size: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 2)
            .onChanged { value in
                let center = CGPoint(x: size / 2, y: size / 2)
                let angle = Double(atan2(value.location.y - center.y, value.location.x - center.x))

                if let lastAngle {
                    var delta = angle - lastAngle
                    if delta > .pi { delta -= 2 * .pi }
                    if delta < -.pi { delta += 2 * .pi }
                    accumulatedRotation += delta

                    let step = Double.pi / 8
                    if accumulatedRotation >= step {
                        onRotate(1)
                        accumulatedRotation -= step
                    } else if accumulatedRotation <= -step {
                        onRotate(-1)
                        accumulatedRotation += step
                    }
                }

                lastAngle = angle
            }
            .onEnded { _ in
                lastAngle = nil
                accumulatedRotation = 0
            }
    }
}

private struct Track {
    let title: String
    let artist: String
}

private enum PlayerScreen: Equatable {
    case mainMenu
    case musicMenu
    case nowPlaying
    case appearance

    var title: String {
        switch self {
        case .mainMenu: return "NANOS"
        case .musicMenu: return "Music"
        case .nowPlaying: return "Now Playing"
        case .appearance: return "Appearance"
        }
    }
}

private enum NanosTheme: String, CaseIterable {
    case graphite = "Graphite"
    case silver = "Silver"
    case blue = "Blue"
    case purple = "Purple"
    case pink = "Pink"

    var bodyColor: Color {
        switch self {
        case .graphite: return Color(red: 0.19, green: 0.20, blue: 0.22)
        case .silver: return Color(red: 0.70, green: 0.72, blue: 0.74)
        case .blue: return Color(red: 0.12, green: 0.48, blue: 0.82)
        case .purple: return Color(red: 0.48, green: 0.28, blue: 0.72)
        case .pink: return Color(red: 0.86, green: 0.30, blue: 0.52)
        }
    }

    var highlightColor: Color {
        switch self {
        case .graphite, .silver: return Color(red: 0.10, green: 0.43, blue: 0.82)
        case .blue: return Color(red: 0.05, green: 0.35, blue: 0.72)
        case .purple: return Color(red: 0.45, green: 0.22, blue: 0.72)
        case .pink: return Color(red: 0.78, green: 0.20, blue: 0.44)
        }
    }
}

#Preview {
    ContentView()
}
