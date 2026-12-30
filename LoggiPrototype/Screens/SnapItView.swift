import SwiftUI

/// The photo being logged, and what people add about it. There's no photo while it's still loading.
@Observable final class Plate {
    private(set) var photo: UIImage?
    /// True when the estimate couldn't tell what's in the photo.
    var isUnclear = false
    var extras: Set<String> = []
    var note = ""

    /// The last photo, in case the new one can't be read.
    private var previous: UIImage?

    func startOver() {
        photo = nil
        previous = nil
        isUnclear = false
        extras = []
        note = ""
    }

    /// Takes the photo away while a new one loads. Keeps what was added, since it's most likely the same plate.
    func makeRoom() {
        previous = photo ?? previous
        photo = nil
        isUnclear = false
    }

    func show(_ new: UIImage?) {
        photo = new ?? previous
        previous = nil
    }
}

/// The ways to add a photo.
struct PhotoSources {
    let library: () -> Void
    let camera: () -> Void
    let files: () -> Void
}

/// Opens a menu with the ways to add a photo, right where it's tapped.
private struct PhotoMenu<Label: View>: View {
    let sources: PhotoSources
    @ViewBuilder let label: Label

    var body: some View {
        Menu {
            Button("Photo Library", systemImage: "photo.on.rectangle", action: sources.library)
            Button("Take Photo", systemImage: "camera", action: { afterMenuCloses(sources.camera) })
            Button("Choose File", systemImage: "folder", action: sources.files)
        } label: {
            label
        }
        .menuOrder(.fixed) // Or it turns around when it opens upward
    }
}

/// The first page of "Snap it", before there's a photo. Measured from the Figma screen "Snap it, start".
struct SnapItStartView: View {
    let close: () -> Void
    let sources: PhotoSources

    var body: some View {
        SheetPage(title: "Snap it", close: close, footnote: "Only the photo you use is sent, without\nits location. Loggi doesn’t keep it.") {
            StatusMessage(title: "What’s on your plate?", detail: "Get the whole plate in the shot.\nFrom above works best.") {
                IconCircle(icon: "photo.badge.plus", color: .white)
            }
            .frame(minHeight: 280)
            .background(Color.surface, in: .rect(cornerRadius: 28, style: .circular))
            .padding(.horizontal, 24)
        } actions: {
            WideButton(color: .brandLime, action: sources.camera) { Label("Take a photo", systemImage: "camera.fill") }
            WideButton(action: sources.library) { Label("Choose a photo", systemImage: "photo.on.rectangle") }
        }
    }
}

/// The second page of "Snap it", with the photo. Measured from the Figma screens "Snap it", "Snap it, estimating"
/// and "Snap it, can't tell".
struct SnapItPhotoView: View {
    @Bindable var plate: Plate
    let sources: PhotoSources
    let typeInstead: () -> Void
    /// Called when the pretend estimate is ready.
    let estimated: () -> Void

    /// How long the pretend estimate takes, in seconds.
    private let estimateTime = 1.2
    /// Quick photos come in without a loader, or it would only flash.
    private let loaderDelay = 0.5
    private let hiddenThings = ["Butter", "Oil", "Dressing", "Sugar", "Cheese"]

    @State private var estimating = false
    /// True once a photo takes long enough to need the loader, like one that's still in iCloud.
    @State private var isSlow = false
    @FocusState private var isTyping: Bool

    var body: some View {
        SheetPage(title: "Snap it", isTyping: isTyping, footnote: plate.isUnclear ? nil : "Only this photo is sent, without\nits location. Loggi doesn’t keep it.") {
            VStack(alignment: .leading, spacing: 16) {
                photoBox
                if plate.isUnclear {
                    StatusMessage(title: "Not sure what that is", detail: "Try more light, and get the\nwhole plate in the shot.", detailColor: .ink, gap: 8) {
                        Image("Buddy/toast-unsure").resizable()
                    }
                    .transition(.swap)
                } else {
                    anythingHidden.transition(.swap)
                }
            }
            .padding(.horizontal, 24)
            .allowsHitTesting(!estimating)
        } actions: {
            Group {
                if plate.isUnclear {
                    PhotoMenu(sources: sources) {
                        Label("Try another photo", systemImage: "camera.fill").wideButton(.brandLime)
                    }
                    WideButton(action: typeInstead) { Text("Type it instead") }
                } else {
                    estimateButton
                }
            }
            .transition(.identity) // Buttons just change
        }
        .task(id: estimating) { await estimate() }
        .task(id: plate.photo == nil) {
            isSlow = false
            guard plate.photo == nil else { return }
            try? await Task.sleep(for: .seconds(loaderDelay))
            if !Task.isCancelled { isSlow = true }
        }
    }

    // MARK: The photo

    private var photoBox: some View {
        // As in Figma, but the photo gets a bit shorter when a small iPhone needs the room.
        let heights: ClosedRange<CGFloat> = plate.isUnclear ? 200 ... 240 : 240 ... 300
        return Color.surface
            .overlay {
                if let photo = plate.photo {
                    Image(uiImage: photo)
                        .resizable()
                        .scaledToFill()
                        .frame(minWidth: 0, maxWidth: .infinity, minHeight: 0, maxHeight: .infinity)
                        .scaleEffect(plate.isUnclear ? 1.12 : 1) // Hides the soft edges the blur makes
                        .blur(radius: plate.isUnclear ? 8 : 0)
                        .allowsHitTesting(false)
                        .accessibilityElement()
                        .accessibilityLabel("Your photo")
                        .transition(.asymmetric(insertion: .opacity, removal: .identity)) // Gone right away, then the new one fades in
                } else if isSlow {
                    EggLoader(text: "Getting your photo…", textDelay: 3 - loaderDelay)
                        .transition(.identity) // Gone before the photo fades in
                }
            }
            .frame(minHeight: heights.lowerBound, maxHeight: heights.upperBound)
            .clipShape(.rect(cornerRadius: 34, style: .circular))
            .overlay(alignment: .bottomLeading) {
                if !plate.isUnclear { changePhoto.padding(12).transition(.identity) }
            }
    }

    private var changePhoto: some View {
        PhotoMenu(sources: sources) {
            Label {
                Text("Change photo")
            } icon: {
                // Icons copy the weight of their text. Regular matches the icons in the menu.
                Image(systemName: "photo.on.rectangle").fontWeight(.regular)
            }
            .font(.system(size: 17, weight: .regular))
            .foregroundStyle(Color.barInk)
            .labelIconToTitleSpacing(6)
            .padding(.horizontal, 20)
            .frame(height: 44)
            .contentShape(.capsule)
        }
        .glassEffect(.regular.interactive(), in: .capsule)
    }

    // MARK: What the photo can't show

    private var anythingHidden: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text.headline("Anything we can’t see?", size: 22)
                .frame(minHeight: 28)
                .accessibilityAddTraits(.isHeader)
            WrappingRow(spacing: 8) {
                ForEach(hiddenThings, id: \.self) { chip($0) }
            }
            TextField("Note", text: $plate.note, prompt: Text("Or add a note").foregroundStyle(Color.softInk))
                .font(.system(size: 17))
                .focused($isTyping)
                .submitLabel(.done)
                .padding(.horizontal, 20)
                .frame(height: 52)
                .overlay { RoundedRectangle(cornerRadius: 20, style: .circular).strokeBorder(Color.hairline, lineWidth: 1.5) }
                .contentShape(.rect)
                .onTapGesture { isTyping = true }
        }
    }

    private func chip(_ name: String) -> some View {
        let isPicked = plate.extras.contains(name)
        return Button {
            if isPicked { plate.extras.remove(name) } else { plate.extras.insert(name) }
        } label: {
            Text(name)
                .font(.system(size: 16, weight: .semibold))
                .padding(.horizontal, 16)
                .frame(height: 44)
                .background(isPicked ? Color.brandLilac : .quiet, in: .capsule)
        }
        .buttonStyle(PressStyle())
        .accessibilityAddTraits(isPicked ? .isSelected : [])
    }

    // MARK: Estimating

    private var estimateButton: some View {
        WideButton(color: estimating || isSlow ? .quiet : .brandLime) {
            estimating = true
            Task { isTyping = false } // A moment later, or the button doesn't move along with the keyboard
        } label: {
            HStack(spacing: 6) {
                if estimating {
                    ProgressView()
                    Text("Estimating…").foregroundStyle(Color.softInk)
                } else {
                    Image(systemName: "sparkles").scaleEffect(y: -1)
                    Text("Estimate this plate")
                }
            }
            .foregroundStyle(isSlow ? Color.softInk : .ink)
        }
        .allowsHitTesting(!estimating && plate.photo != nil)
    }

    private func estimate() async {
        guard estimating, let photo = plate.photo else { return }
        async let hasFood = photo.hasFood()
        try? await Task.sleep(for: .seconds(estimateTime))
        let isUnclear = await !hasFood
        guard !Task.isCancelled else { return }
        if isUnclear {
            withAnimation(.smooth(duration: 0.35)) {
                plate.isUnclear = true
                estimating = false
            }
            return
        }
        estimated()

        // Once it's out of view, get the button ready for anyone who comes back.
        try? await Task.sleep(for: .seconds(1.2))
        estimating = false
    }
}

/// Puts things next to each other, and starts a new row when one is full.
private struct WrappingRow: Layout {
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let spots = spots(for: subviews, width: proposal.width ?? .infinity)
        return CGSize(width: spots.map(\.maxX).max() ?? 0, height: spots.map(\.maxY).max() ?? 0)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for (view, spot) in zip(subviews, spots(for: subviews, width: bounds.width)) {
            view.place(at: CGPoint(x: bounds.minX + spot.minX, y: bounds.minY + spot.minY), proposal: .unspecified)
        }
    }

    private func spots(for views: Subviews, width: CGFloat) -> [CGRect] {
        var next = CGPoint.zero
        return views.map { view in
            let size = view.sizeThatFits(.unspecified)
            if next.x > 0, next.x + size.width > width + 0.5 { next = CGPoint(x: 0, y: next.y + size.height + spacing) }
            defer { next.x += size.width + spacing }
            return CGRect(origin: next, size: size)
        }
    }
}

#Preview("Start") {
    NavigationStack { SnapItStartView(close: {}, sources: PhotoSources(library: {}, camera: {}, files: {})) }
}

#Preview("Photo") {
    let plate = Plate()
    NavigationStack {
        SnapItPhotoView(plate: plate, sources: PhotoSources(library: {}, camera: {}, files: {}), typeInstead: {}, estimated: {})
    }
    .onAppear { plate.show(UIImage(resource: .samplePlate)) }
}
