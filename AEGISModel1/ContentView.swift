import SwiftUI

private enum AEGISStyle {
    static let background = Color(red: 0.035, green: 0.055, blue: 0.09)
    static let panel = Color(red: 0.075, green: 0.105, blue: 0.15)
    static let panel2 = Color(red: 0.10, green: 0.14, blue: 0.19)
    static let cyan = Color(red: 0.18, green: 0.88, blue: 0.88)
    static let muted = Color(red: 0.58, green: 0.66, blue: 0.75)
}

private enum AEGISReferences {
    static let heart = URL(string: "https://upload.wikimedia.org/wikipedia/commons/b/bf/Echocardiogram_4chambers.jpg")!
    static let lungs = URL(string: "https://www.frontiersin.org/files/Articles/1505114/xml-images/fmed-11-1505114-g002.webp")!
}

struct ContentView: View {
    var body: some View {
        TabView {
            LiveScanView()
                .tabItem { Label("Live Scan", systemImage: "waveform.path.ecg") }
            MyScansView()
                .tabItem { Label("My Scans", systemImage: "square.stack.3d.up") }
            AnalysisView()
                .tabItem { Label("AI Analysis", systemImage: "sparkles") }
            DeviceView()
                .tabItem { Label("Device", systemImage: "cpu") }
        }
        .tint(AEGISStyle.cyan)
        .background(AEGISStyle.background)
    }
}

struct ScreenHeader: View {
    let subtitle: String
    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("AEGIS")
                    .font(.system(size: 27, weight: .black, design: .rounded))
                    .tracking(4)
                Text(subtitle.uppercased())
                    .font(.caption2.weight(.semibold))
                    .tracking(2)
                    .foregroundStyle(AEGISStyle.muted)
            }
            Spacer()
            HStack(spacing: 6) {
                Circle().fill(.orange).frame(width: 7, height: 7)
                Text("DEMO MODE")
                    .font(.system(size: 10, weight: .bold))
                    .tracking(1)
            }
            .padding(.horizontal, 10).padding(.vertical, 8)
            .background(Color.orange.opacity(0.13), in: Capsule())
            .overlay(Capsule().stroke(Color.orange.opacity(0.35), lineWidth: 1))
        }
    }
}

struct DemoNotice: View {
    var body: some View {
        HStack(alignment: .top, spacing: 9) {
            Image(systemName: "info.circle.fill").foregroundStyle(.orange)
            Text("Reference/demo data only — no live AEGIS hardware is connected. These are published examples, not scans from this vest or this phone.")
                .font(.caption)
                .foregroundStyle(Color.white.opacity(0.82))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .background(Color.orange.opacity(0.10), in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.orange.opacity(0.25), lineWidth: 1))
    }
}

struct LiveScanView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenHeader(subtitle: "Cardiopulmonary monitor")
                    DemoNotice()
                    HStack(spacing: 10) {
                        MetricTile(title: "ECG", value: "—", detail: "No sensor connected", icon: "waveform.path.ecg")
                        MetricTile(title: "EIT", value: "Standby", detail: "Reference image", icon: "lungs")
                    }
                    ReferenceImageCard(
                        title: "HEART • ECHOCARDIOGRAM",
                        subtitle: "Apical four-chamber reference image",
                        url: AEGISReferences.heart,
                        footer: "Published educational echocardiogram • Wikimedia Commons",
                        explanation: "A real published echocardiogram example. It is not being captured by AEGIS hardware."
                    )
                    ReferenceImageCard(
                        title: "LUNGS • EIT",
                        subtitle: "Regional ventilation distribution reference",
                        url: AEGISReferences.lungs,
                        footer: "Published clinical EIT figure • Frontiers in Medicine, 2025",
                        explanation: "A published EIT functional map. EIT maps impedance changes; it is not an anatomical photograph or CT image."
                    )
                    ECGDemoCard()
                    Text("The proposed TX7332 pulser, AFE5832 receiver, transducer, AD5940 and electrode network are not yet integrated. This screen is a visual product demo, not a hardware capability claim.")
                        .font(.footnote)
                        .foregroundStyle(AEGISStyle.muted)
                }
                .padding(16)
            }
            .background(AEGISStyle.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct MetricTile: View {
    let title: String
    let value: String
    let detail: String
    let icon: String
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon).font(.caption.weight(.bold)).foregroundStyle(AEGISStyle.cyan)
            Text(value).font(.title2.bold()).foregroundStyle(.white)
            Text(detail).font(.caption2).foregroundStyle(AEGISStyle.muted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct ReferenceImageCard: View {
    let title: String
    let subtitle: String
    let url: URL
    let footer: String
    let explanation: String

    @State private var showViewer = false
    @State private var reloadID = UUID()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.caption.weight(.bold)).tracking(1.1).foregroundStyle(AEGISStyle.cyan)
                Text(subtitle).font(.subheadline.weight(.semibold)).foregroundStyle(.white)
            }

            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    Button {
                        showViewer = true
                    } label: {
                        image
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity)
                            .background(.black)
                            .overlay(alignment: .bottomTrailing) {
                                Label("Tap to enlarge", systemImage: "arrow.up.left.and.arrow.down.right")
                                    .font(.caption2.weight(.semibold))
                                    .padding(8)
                                    .foregroundStyle(.white)
                                    .background(.black.opacity(0.72), in: Capsule())
                                    .padding(9)
                            }
                    }
                    .buttonStyle(.plain)

                case .failure:
                    VStack(spacing: 10) {
                        Image(systemName: "photo.badge.exclamationmark")
                            .font(.system(size: 28))
                            .foregroundStyle(.orange)
                        Text("Image could not be loaded")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                        Text("Check the iPhone's internet connection, then retry.")
                            .font(.caption)
                            .foregroundStyle(AEGISStyle.muted)
                            .multilineTextAlignment(.center)
                        Button {
                            reloadID = UUID()
                        } label: {
                            Label("Retry image", systemImage: "arrow.clockwise")
                        }
                        .buttonStyle(.bordered)
                        .tint(AEGISStyle.cyan)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 210)
                    .background(.black, in: RoundedRectangle(cornerRadius: 12))

                case .empty:
                    VStack(spacing: 9) {
                        ProgressView().tint(AEGISStyle.cyan)
                        Text("Loading published reference image…")
                            .font(.caption)
                            .foregroundStyle(AEGISStyle.muted)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 210)
                    .background(.black, in: RoundedRectangle(cornerRadius: 12))

                @unknown default:
                    EmptyView()
                }
            }
            .id(reloadID)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            Text(footer).font(.caption2).foregroundStyle(AEGISStyle.muted)
        }
        .padding(14)
        .background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 18))
        .fullScreenCover(isPresented: $showViewer) {
            ReferenceImageViewer(
                title: title,
                subtitle: subtitle,
                url: url,
                explanation: explanation
            )
        }
    }
}

struct ReferenceImageViewer: View {
    let title: String
    let subtitle: String
    let url: URL
    let explanation: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    case .failure:
                        ContentUnavailableView(
                            "Image unavailable",
                            systemImage: "photo.badge.exclamationmark",
                            description: Text("The published reference image could not be loaded. Check your internet connection.")
                        )
                        .foregroundStyle(.white)
                    case .empty:
                        ProgressView("Loading image…").tint(AEGISStyle.cyan).foregroundStyle(.white)
                    @unknown default:
                        EmptyView()
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(AEGISStyle.cyan)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Text(explanation)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.82))
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .background(.ultraThinMaterial)
            }
        }
        .preferredColorScheme(.dark)
    }
}

struct ECGDemoCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("ECG • DISPLAY PREVIEW").font(.caption.weight(.bold)).tracking(1).foregroundStyle(AEGISStyle.cyan)
            ECGWaveform()
                .frame(height: 90)
                .padding(8)
                .background(.black.opacity(0.65), in: RoundedRectangle(cornerRadius: 12))
            Text("Illustrative waveform only — ADS1298 hardware data is not being sampled.")
                .font(.caption2).foregroundStyle(AEGISStyle.muted)
        }
        .padding(14)
        .background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct ECGWaveform: View {
    var body: some View {
        Canvas { context, size in
            var grid = Path()
            stride(from: 0.0, through: size.width, by: 20).forEach { x in
                grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height))
            }
            stride(from: 0.0, through: size.height, by: 20).forEach { y in
                grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(grid, with: .color(.white.opacity(0.08)), lineWidth: 0.5)
            let points: [CGFloat] = [0.52,0.52,0.50,0.48,0.52,0.54,0.52,0.52,0.50,0.46,0.52,0.58,0.20,0.78,0.48,0.52,0.52,0.50,0.43,0.52,0.55,0.52,0.52,0.49,0.46,0.52,0.58,0.18,0.79,0.48,0.52,0.52,0.50,0.46,0.52,0.55,0.52]
            var line = Path()
            for (index, value) in points.enumerated() {
                let point = CGPoint(x: CGFloat(index) / CGFloat(points.count - 1) * size.width, y: value * size.height)
                if index == 0 { line.move(to: point) } else { line.addLine(to: point) }
            }
            context.stroke(line, with: .color(AEGISStyle.cyan), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

struct MyScansView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenHeader(subtitle: "Scan library")
                    DemoNotice()
                    Text("REFERENCE EXAMPLES").font(.caption.weight(.bold)).tracking(1.2).foregroundStyle(AEGISStyle.muted)

                    ScanRow(
                        title: "Heart • Apical 4 chamber",
                        detail: "Published reference echocardiogram",
                        date: "Example",
                        previewURL: AEGISReferences.heart,
                        explanation: "Published echocardiogram reference image. Not captured by AEGIS."
                    )
                    ScanRow(
                        title: "Lung • EIT ventilation map",
                        detail: "Published clinical EIT figure",
                        date: "Example",
                        previewURL: AEGISReferences.lungs,
                        explanation: "Published EIT functional map. It shows relative impedance/ventilation distribution, not anatomical lung photography."
                    )
                    ScanRow(
                        title: "ECG waveform",
                        detail: "Illustrative signal preview",
                        date: "Demo",
                        previewURL: nil,
                        explanation: "Illustrative ECG trace only."
                    )
                    Text("These are reference examples. Saving real scan sessions and date comparisons will be enabled after the validated hardware acquisition pipeline is connected.")
                        .font(.footnote).foregroundStyle(AEGISStyle.muted)
                }.padding(16)
            }
            .background(AEGISStyle.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct ScanRow: View {
    let title: String
    let detail: String
    let date: String
    let previewURL: URL?
    let explanation: String

    @ViewBuilder
    var body: some View {
        if let previewURL {
            NavigationLink {
                ReferenceImageDetailScreen(title: title, url: previewURL, explanation: explanation)
            } label: {
                rowContent
            }
            .buttonStyle(.plain)
        } else {
            rowContent
        }
    }

    private var rowContent: some View {
        HStack(spacing: 12) {
            Image(systemName: "waveform.path").font(.title2).foregroundStyle(AEGISStyle.cyan)
                .frame(width: 46, height: 46).background(AEGISStyle.panel2, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.subheadline.bold()).foregroundStyle(.white)
                Text(detail).font(.caption).foregroundStyle(AEGISStyle.muted)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(date).font(.caption2.weight(.bold)).foregroundStyle(.orange)
                if previewURL != nil {
                    Image(systemName: "chevron.right").font(.caption.bold()).foregroundStyle(AEGISStyle.muted)
                }
            }
        }
        .padding(13)
        .background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 15))
    }
}

struct ReferenceImageDetailScreen: View {
    let title: String
    let url: URL
    let explanation: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text(title).font(.headline).foregroundStyle(.white)
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFit().frame(maxWidth: .infinity)
                            .background(.black)
                    case .failure:
                        ContentUnavailableView("Image unavailable", systemImage: "photo.badge.exclamationmark")
                            .frame(height: 220)
                    case .empty:
                        ProgressView("Loading…").tint(AEGISStyle.cyan).frame(maxWidth: .infinity).frame(height: 220)
                    @unknown default:
                        EmptyView()
                    }
                }
                Text(explanation).font(.caption).foregroundStyle(AEGISStyle.muted)
            }
            .padding(16)
        }
        .background(AEGISStyle.background.ignoresSafeArea())
        .navigationTitle("Reference scan")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct AnalysisView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenHeader(subtitle: "Research insights")
                    DemoNotice()
                    VStack(alignment: .leading, spacing: 8) {
                        Text("AI ANALYSIS").font(.caption.weight(.bold)).tracking(1.2).foregroundStyle(AEGISStyle.cyan)
                        Text("Analysis is not available in this demo").font(.title3.bold())
                        Text("No patient measurements or reconstructed AEGIS images exist yet. The cards below show the planned presentation, not calculated results.")
                            .font(.subheadline).foregroundStyle(AEGISStyle.muted)
                    }
                    .padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 18))
                    PlannedMetric(title: "Cardiac measurements", detail: "Heart rate • chamber dimensions • image quality", status: "Awaiting validated ultrasound data")
                    PlannedMetric(title: "Lung ventilation", detail: "Regional impedance change • ventilation distribution", status: "Awaiting calibrated EIT data")
                    PlannedMetric(title: "Longitudinal trends", detail: "Compare acquisitions across dates", status: "Requires saved patient scans")
                    PlannedMetric(title: "Uncertainty & provenance", detail: "Signal quality • confidence • missing data", status: "Must be computed and validated")
                }.padding(16)
            }
            .background(AEGISStyle.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}

struct PlannedMetric: View {
    let title: String
    let detail: String
    let status: String
    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.headline)
            Text(detail).font(.caption).foregroundStyle(AEGISStyle.muted)
            Label(status, systemImage: "clock").font(.caption2.weight(.semibold)).foregroundStyle(.orange)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(15)
        .background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct DeviceView: View {
    private let components: [(String, String, String)] = [
        ("ESP32-S3-WROOM-1", "Wireless control concept", "Wi-Fi / Bluetooth LE"),
        ("ADS1298", "8-channel ECG analogue front end", "ECG acquisition"),
        ("AD5940", "Precision impedance AFE", "Experimental EIT path"),
        ("ADG706 × 4", "Analogue electrode switching", "EIT channel routing"),
        ("TX7332", "Ultrasound pulser candidate", "Transmit path • not yet validated"),
        ("AFE5832", "Ultrasound receiver candidate", "Receive path • not yet validated"),
        ("Phased-array transducer", "Cardiac ultrasound probe", "Compatibility still to be established"),
        ("BMI270 / MAX30205", "Motion and temperature sensors", "Auxiliary sensing")
    ]
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    ScreenHeader(subtitle: "Wearable hardware")
                    DemoNotice()
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("CHEST MODULE").font(.caption.weight(.bold)).tracking(1).foregroundStyle(AEGISStyle.cyan)
                            Text("Not connected").font(.title2.bold())
                            Text("Bluetooth pairing will be implemented after firmware is available.")
                                .font(.caption).foregroundStyle(AEGISStyle.muted)
                        }
                        Spacer()
                        Image(systemName: "antenna.radiowaves.left.and.right")
                            .font(.system(size: 30)).foregroundStyle(AEGISStyle.cyan)
                    }
                    .padding(16).background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 18))
                    Text("PROPOSED COMPONENT MAP").font(.caption.weight(.bold)).tracking(1.1).foregroundStyle(AEGISStyle.muted)
                    ForEach(components, id: \.0) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(item.0).font(.subheadline.bold()).foregroundStyle(.white)
                            Text(item.1).font(.caption).foregroundStyle(AEGISStyle.muted)
                            Text(item.2).font(.caption2.weight(.semibold)).foregroundStyle(AEGISStyle.cyan)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(13)
                        .background(AEGISStyle.panel, in: RoundedRectangle(cornerRadius: 14))
                    }
                    Text("Component selection and seller authenticity do not establish a working system. End-to-end electrical, acoustic, thermal, EMC and patient-safety verification is still required.")
                        .font(.footnote).foregroundStyle(AEGISStyle.muted)
                }.padding(16)
            }
            .background(AEGISStyle.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }
}
