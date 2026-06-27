import SwiftUI

struct ContentView: View {

    // MARK: - Data

    private let games = GameCatalog.all

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    // MARK: - Animation States

    @State private var heroGlow = false
    @State private var rotatePlanet = false
    @State private var floatingPlanet = false
    @State private var headerOffset: CGFloat = 0

    var body: some View {

        NavigationStack {

            GeometryReader { proxy in

                ZStack(alignment: .top) {

                    ArcadeBackground()
                    
                    ShootingStarsOverlay()

                    VStack(spacing: 0) {
                        
                        HeroSection(
                            games: games,
                            heroGlow: heroGlow,
                            rotatePlanet: rotatePlanet,
                            floatingPlanet: floatingPlanet
                        )
                        .padding(.horizontal, 22)
                        .padding(.top, proxy.safeAreaInsets.top + 16)
                        .padding(.bottom, 8)
                        .background(
                            LinearGradient(
                                colors: [
                                    .black.opacity(0.4),
                                    .clear
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .zIndex(1)

                        ScrollView(showsIndicators: false) {

                            VStack(alignment: .leading, spacing: 18) {

                                SectionTitle(title: "Pick a Game")
                                    .padding(.top, 12)

                                LazyVStack(spacing: 18) {

                                    ForEach(Array(games.enumerated()),
                                            id: \.element.id) { index, game in

                                        NavigationLink {

                                            game.destination

                                        } label: {

                                            PremiumGameCard(
                                                game: game,
                                                index: index + 1
                                            )

                                        }
                                        .buttonStyle(ScaleButtonStyle())
                                        .disabled(!game.isAvailable)
                                    }

                                    ComingSoonCard()
                                }
                            }
                            .padding(.horizontal, 22)
                            .padding(.bottom, 120)
                        }
                    }
                }
                .ignoresSafeArea()
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .onAppear {

            guard !reduceMotion else { return }

            withAnimation(
                .easeInOut(duration: 2.5)
                .repeatForever(autoreverses: true)
            ) {
                heroGlow.toggle()
            }

            withAnimation(
                .linear(duration: 40)
                .repeatForever(autoreverses: false)
            ) {
                rotatePlanet.toggle()
            }

            withAnimation(
                .easeInOut(duration: 3)
                .repeatForever(autoreverses: true)
            ) {
                floatingPlanet.toggle()
            }
        }
    }
}

// MARK: - Hero Section

struct HeroSection: View {

    let games: [GameDefinition]

    let heroGlow: Bool
    let rotatePlanet: Bool
    let floatingPlanet: Bool

    var body: some View {

        HStack(alignment: .top, spacing: 12) {

            VStack(alignment: .leading, spacing: 14) {

                Label("NOVA ARCADE",
                      systemImage: "sparkles")
                    .font(.caption.bold())
                    .tracking(3)
                    .foregroundStyle(.white.opacity(0.55))

                VStack(alignment: .leading, spacing: -6) {

                    Text("GAME")
                        .font(.system(size: 18,
                                      weight: .bold,
                                      design: .rounded))
                        .tracking(8)
                        .foregroundStyle(.white.opacity(0.45))

                    Text("ARCADE")
                        .font(.system(size: 42,
                                      weight: .black,
                                      design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    .cyan,
                                    .blue,
                                    .purple,
                                    .pink
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(
                            color: .purple.opacity(heroGlow ? 0.7 : 0.3),
                            radius: heroGlow ? 35 : 12
                        )
                }

                Text("""
Five beautiful mini games
crafted with SwiftUI.
""")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.68))

                HStack(spacing: 12) {

                    HeroBadge(
                        icon: "gamecontroller.fill",
                        text: "\(games.count) Games"
                    )

                    HeroBadge(
                        icon: "bolt.fill",
                        text: "Instant Play"
                    )
                }
            }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
        }
        .padding(18)
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 34)
                .fill(.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 34)
                .stroke(.white.opacity(0.08))
        )
    }
}

// MARK: - Badge

struct HeroBadge: View {

    let icon: String
    let text: String

    var body: some View {

        HStack(spacing: 8) {

            Image(systemName: icon)

            Text(text)
                .font(.caption.bold())

        }
        .foregroundStyle(.white)

        .padding(.horizontal,16)
        .padding(.vertical,10)

        .background(
            Capsule()
                .fill(.white.opacity(0.08))
        )
        .overlay(
            Capsule()
                .stroke(.white.opacity(0.08))
        )
    }
}
// MARK: - Planet

// MARK: - Premium Planet

struct PlanetView: View {

    let rotatePlanet: Bool
    let floatingPlanet: Bool

    var body: some View {

        ZStack {

            // MARK: Background Glow

            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.purple.opacity(0.9),
                            Color.blue.opacity(0.45),
                            .clear
                        ],
                        center: .center,
                        startRadius: 20,
                        endRadius: 120
                    )
                )
                .frame(width: 150, height: 150)
                .blur(radius: 24)

            // MARK: Main Planet

            Circle()
                .fill(

                    AngularGradient(

                        colors: [

                            Color.blue,

                            Color.cyan,

                            Color.purple,

                            Color.indigo,

                            Color.blue

                        ],

                        center: .center
                    )

                )
                .frame(width: 88, height: 88)

                .overlay{

                    Circle()

                        .fill(

                            RadialGradient(

                                colors:[

                                    .white.opacity(0.35),

                                    .clear

                                ],

                                center:.topLeading,

                                startRadius:4,

                                endRadius:70

                            )

                        )
                }

                .overlay{

                    Circle()

                        .stroke(

                            .white.opacity(0.18),

                            lineWidth:1.2

                        )

                }

                .shadow(

                    color:.purple.opacity(0.7),

                    radius:35

                )

            // MARK: Orbit Ring

            Ellipse()

                .stroke(

                    LinearGradient(

                        colors:[

                            .pink,

                            .purple,

                            .orange

                        ],

                        startPoint:.leading,

                        endPoint:.trailing

                    ),

                    lineWidth:6

                )

                .frame(width: 115, height: 38)

                .rotationEffect(.degrees(-20))

            // MARK: Small Moon

            Circle()

                .fill(.cyan)

                .frame(width:14,height:14)

                .offset(x: 38, y: -24)

                .shadow(color:.cyan,radius:10)

            // MARK: Highlights

            Circle()

                .fill(.white.opacity(0.28))

                .frame(width:18,height:18)

                .offset(x: -18, y: -22)

            Circle()

                .fill(.white.opacity(0.10))

                .frame(width:34,height:34)

                .offset(x: 16, y: 12)

            // MARK: Meteor

            Capsule()

                .fill(

                    LinearGradient(

                        colors:[

                            .white,

                            .cyan,

                            .clear

                        ],

                        startPoint:.leading,

                        endPoint:.trailing

                    )

                )

                .frame(width: 60, height: 3)

                .rotationEffect(.degrees(-35))

                .offset(x: 38, y: -52)

        }
        .rotationEffect(
            .degrees(
                rotatePlanet ? 360 : 0
            )
        )
        .offset(
            y: floatingPlanet ? -8 : 8
        )
        .animation(
            .linear(duration:40),
            value: rotatePlanet
        )
        .animation(
            .easeInOut(duration:3),
            value: floatingPlanet
        )
        .frame(width: 130, height: 130)
        .clipped()
    }
}
// MARK: - Animated Background

struct ArcadeBackground: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {

        TimelineView(
            .animation(
                minimumInterval: reduceMotion ? 60 : 1 / 30
            )
        ) { timeline in

            let time = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in

                // MARK: Base Gradient

                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(red: 0.04, green: 0.05, blue: 0.12),
                            Color(red: 0.03, green: 0.03, blue: 0.08),
                            Color(red: 0.02, green: 0.01, blue: 0.05)
                        ]),
                        startPoint: .zero,
                        endPoint: CGPoint(
                            x: size.width,
                            y: size.height
                        )
                    )
                )

                // MARK: Glowing Blobs

                for i in 0..<5 {

                    let radius: CGFloat = 150

                    let x =
                    size.width *
                    CGFloat(
                        0.15 +
                        Double(i) * 0.18 +
                        sin(time * 0.18 + Double(i)) * 0.05
                    )

                    let y =
                    size.height *
                    CGFloat(
                        0.12 +
                        Double(i) * 0.15 +
                        cos(time * 0.22 + Double(i)) * 0.06
                    )

                    let rect = CGRect(
                        x: x - radius,
                        y: y - radius,
                        width: radius * 2,
                        height: radius * 2
                    )

                    let hue = 0.60 + Double(i) * 0.05

                    context.drawLayer { layer in

                        layer.addFilter(.blur(radius: 80))

                        layer.fill(
                            Path(ellipseIn: rect),
                            with: .color(
                                Color(
                                    hue: hue,
                                    saturation: 0.8,
                                    brightness: 1
                                )
                                .opacity(0.14)
                            )
                        )
                    }
                }

                // MARK: Stars

                for index in 0..<180 {

                    let seed = Double(index)

                    let x =
                    CGFloat(
                        (sin(seed * 9.2) + 1) / 2
                    ) * size.width

                    let y =
                    CGFloat(
                        (cos(seed * 6.4) + 1) / 2
                    ) * size.height

                    let alpha =
                    0.2 +
                    0.8 *
                    abs(
                        sin(
                            time * 2.2 +
                            seed
                        )
                    )

                    let starSize =
                    CGFloat(
                        1 +
                        seed.truncatingRemainder(dividingBy: 2)
                    )

                    context.fill(

                        Path(
                            ellipseIn: CGRect(
                                x: x,
                                y: y,
                                width: starSize,
                                height: starSize
                            )
                        ),

                        with: .color(
                            .white.opacity(alpha * 0.65)
                        )
                    )
                }

                // MARK: Floating Particles

                for i in 0..<40 {

                    let seed = Double(i)

                    let x =
                    CGFloat(
                        (sin(seed * 3.4) + 1) / 2
                    ) * size.width

                    let y =
                    (
                        CGFloat(seed * 45)
                        + CGFloat(time * 25)
                    )
                    .truncatingRemainder(
                        dividingBy: size.height + 80
                    ) - 40

                    context.fill(

                        Path(
                            ellipseIn: CGRect(
                                x: x,
                                y: y,
                                width: 4,
                                height: 4
                            )
                        ),

                        with: .color(
                            Color.cyan.opacity(0.18)
                        )
                    )
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Shooting Stars Overlay

struct ShootingStarsOverlay: View {

    @Environment(\.accessibilityReduceMotion)
    private var reduceMotion

    var body: some View {

        TimelineView(
            .animation(minimumInterval: reduceMotion ? 60 : 1 / 60)
        ) { timeline in

            let time = timeline.date.timeIntervalSinceReferenceDate

            Canvas { context, size in

                // MARK: Shooting Stars

                for i in 0..<4 {

                    let progress =
                    (time * 0.10 + Double(i) * 0.28)
                        .truncatingRemainder(dividingBy: 1)

                    let x =
                    size.width * CGFloat(progress)

                    let y =
                    size.height * CGFloat(0.15 + Double(i) * 0.18)

                    var path = Path()

                    path.move(to: CGPoint(x: x, y: y))

                    path.addLine(
                        to: CGPoint(
                            x: x - 80,
                            y: y + 40
                        )
                    )

                    context.stroke(
                        path,
                        with: .linearGradient(
                            Gradient(colors: [
                                .white,
                                .cyan.opacity(0.7),
                                .clear
                            ]),
                            startPoint: CGPoint(x: x, y: y),
                            endPoint: CGPoint(
                                x: x - 80,
                                y: y + 40
                            )
                        ),
                        style: StrokeStyle(
                            lineWidth: 2,
                            lineCap: .round
                        )
                    )

                    context.fill(
                        Path(
                            ellipseIn: CGRect(
                                x: x - 2,
                                y: y - 2,
                                width: 5,
                                height: 5
                            )
                        ),
                        with: .color(.white)
                    )
                }

                // MARK: Floating Sparkles

                for index in 0..<45 {

                    let seed = Double(index)

                    let x =
                    CGFloat(
                        (sin(seed * 3.5) + 1) / 2
                    ) * size.width

                    let y =
                    CGFloat(
                        (cos(seed * 2.7 + time * 0.3) + 1) / 2
                    ) * size.height

                    let alpha =
                    abs(
                        sin(time * 2 + seed)
                    )

                    context.fill(

                        Path(
                            ellipseIn: CGRect(
                                x: x,
                                y: y,
                                width: 2,
                                height: 2
                            )
                        ),

                        with: .color(
                            .cyan.opacity(alpha * 0.8)
                        )
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Premium Game Card

// MARK: - Premium Game Card V2

struct PremiumGameCard: View {

    let game: GameDefinition
    let index: Int

    @State private var animateBorder = false

    var body: some View {

        HStack(spacing: 12) {

            // MARK: Icon

            ZStack {

                RoundedRectangle(cornerRadius: 20)
                    .fill(
                        LinearGradient(
                            colors: [
                                game.accent.opacity(0.40),
                                game.accent.opacity(0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                RoundedRectangle(cornerRadius: 20)
                    .stroke(game.accent.opacity(0.35), lineWidth: 1)

                Circle()
                    .fill(game.accent.opacity(0.45))
                    .frame(width: 36, height: 36)
                    .blur(radius: 12)

                Image(systemName: game.icon)
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.white)
                    .shadow(color: game.accent, radius: 12)

            }
            .frame(width: 72, height: 72)

            // MARK: Info

            VStack(alignment: .leading, spacing: 8) {

                HStack(spacing: 8) {

                    Text(game.title)
                        .font(.headline.bold())
                        .lineLimit(1)

                    Text(String(format: "%02d", index))
                        .font(.caption2.bold())
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(game.accent.opacity(0.15))
                        .clipShape(Capsule())
                        .foregroundStyle(game.accent)
                }

                Text(game.subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {

                    Image(systemName: "bolt.fill")

                    Text("Instant Play")
                        .font(.caption2.bold())

                }
                .foregroundStyle(game.accent)

            }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

            // MARK: Arrow

            ZStack {

                Circle()
                    .fill(game.accent.opacity(0.15))

                Circle()
                    .stroke(game.accent.opacity(0.35))

                Image(systemName: "arrow.right")
                    .font(.subheadline.bold())
                    .foregroundStyle(game.accent)

            }
            .frame(width: 44, height: 44)

        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .frame(height: 140)

        .background{

            RoundedRectangle(cornerRadius:32)

                .fill(.ultraThinMaterial)

                .overlay{

                    LinearGradient(

                        colors:[
                            .white.opacity(0.14),
                            .clear,
                            .white.opacity(0.04)
                        ],

                        startPoint:.topLeading,

                        endPoint:.bottomTrailing
                    )
                    .clipShape(
                        RoundedRectangle(cornerRadius:32)
                    )
                }

        }

        .overlay{

            RoundedRectangle(cornerRadius:32)

                .stroke(

                    LinearGradient(

                        colors:[
                            game.accent.opacity(animateBorder ? 1 : 0.3),
                            .white.opacity(0.08),
                            game.accent.opacity(animateBorder ? 0.25 : 0.7)
                        ],

                        startPoint:.topLeading,

                        endPoint:.bottomTrailing
                    ),

                    lineWidth:1.4
                )

        }

        .shadow(
            color: game.accent.opacity(0.22),
            radius: 22,
            y: 10
        )

        .overlay(alignment:.top){

            RoundedRectangle(cornerRadius:32)
                .fill(

                    LinearGradient(

                        colors:[
                            .white.opacity(0.14),
                            .clear
                        ],

                        startPoint:.top,

                        endPoint:.bottom
                    )

                )
                .frame(height:40)
                .clipShape(
                    RoundedRectangle(cornerRadius:32)
                )

        }

        .onAppear{

            withAnimation(
                .easeInOut(duration:2)
                .repeatForever(autoreverses:true)
            ){

                animateBorder.toggle()

            }

        }

    }
}

// MARK: - Section Title

struct SectionTitle: View {

    let title: String

    var body: some View {

        HStack(spacing: 12) {

            RoundedRectangle(cornerRadius: 10)
                .fill(
                    LinearGradient(
                        colors: [.cyan, .purple],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 28, height: 3)

            Text(title.uppercased())
                .font(.caption.bold())
                .tracking(3)
                .foregroundStyle(.white.opacity(0.55))

            Spacer()
        }
    }
}

// MARK: - Coming Soon Card

struct ComingSoonCard: View {

    var body: some View {

        HStack(spacing: 12) {

            ZStack {

                RoundedRectangle(cornerRadius: 18)
                    .fill(.white.opacity(0.05))
                    .frame(width: 72, height: 72)

                RoundedRectangle(cornerRadius: 18)
                    .stroke(.white.opacity(0.08))

                Image(systemName: "sparkles")
                    .font(.system(size: 22))
                    .foregroundStyle(.white.opacity(0.35))
            }

            VStack(alignment: .leading, spacing: 6) {

                Text("More Games Coming")
                    .font(.headline.bold())
                    .lineLimit(1)

                Text("New cosmic adventures will arrive soon.")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text("COMING SOON")
                    .font(.caption2.bold())
                    .tracking(2)
                    .foregroundStyle(.cyan)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(Color.cyan.opacity(0.15))
                    )
            }
            .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)

            Image(systemName: "clock.fill")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .frame(height: 130)
        .background(
            RoundedRectangle(cornerRadius: 30)
                .fill(.white.opacity(0.04))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 30)
                .strokeBorder(
                    .white.opacity(0.08),
                    style: StrokeStyle(
                        lineWidth: 1,
                        dash: [8, 6]
                    )
                )
        )
    }
}

// MARK: - Card Animation

struct ScaleButtonStyle: ButtonStyle {

    func makeBody(configuration: Configuration) -> some View {

        configuration.label
            .scaleEffect(
                configuration.isPressed ? 0.96 : 1
            )
            .opacity(
                configuration.isPressed ? 0.9 : 1
            )
            .animation(
                .spring(
                    response: 0.35,
                    dampingFraction: 0.75
                ),
                value: configuration.isPressed
            )
    }
}

