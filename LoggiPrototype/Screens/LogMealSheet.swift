import PhotosUI
import SwiftUI

/// The ways to log a meal that this prototype has.
enum Way: String, CaseIterable {
    case typeIt = "Type it"
    case snapIt = "Snap it"
}

/// Logging a meal, as steps in one sheet: Type it or Snap it first, then Look right?.
///
/// Everything that moves here is Apple's: the sheet, the page that slides in as a rounded card, the X that
/// melts into a back arrow, and swiping from the left edge to go back. This can go into Loggi as it is.
struct LogMealSheet: View {
    let way: Way
    let food: Food
    /// Seconds to add to every photo, only to try out the loader.
    var extraWait = 0.0
    let close: () -> Void

    private enum Step: Hashable { case photo, allowCamera, cameraOff, typeIt, lookRight(Way), enterTotal(Int, words: String) }

    @State private var steps: [Step] = []
    @State private var typed = MealItem.typed
    @State private var plate = Plate()
    @State private var showsCamera = false
    @State private var showsPhotos = false
    @State private var showsFiles = false
    @State private var chosenPhoto: PhotosPickerItem?
    /// A photo that was just taken, until the camera is out of the way.
    @State private var takenPhoto: UIImage?
    @State private var loading: Task<Void, Never>?

    /// How long iPhone's photo and file pickers take to slide away, in seconds.
    private let pickerCloses = 0.3

    var body: some View {
        NavigationStack(path: $steps) {
            firstPage.navigationDestination(for: Step.self, destination: page)
        }
        .fullScreenCover(isPresented: $showsCamera, onDismiss: useTakenPhoto) {
            Camera { photo in
                takenPhoto = photo
                closeCameraPages()
                if steps.first == .photo { useTakenPhoto() } // Already there when the camera closes
                showsCamera = false
            }
            .ignoresSafeArea()
        }
        .photosPicker(isPresented: $showsPhotos, selection: $chosenPhoto, matching: .images, preferredItemEncoding: .current) // As it is, converting it first is slow
        .onChange(of: chosenPhoto) { loadChosenPhoto() }
        .fileImporter(isPresented: $showsFiles, allowedContentTypes: [.image]) { result in
            if case .success(let file) = result { load(file) }
        }
    }

    @ViewBuilder private var firstPage: some View {
        switch way {
        case .typeIt:
            TypeItView(typed: $typed, close: close) { steps.append(.lookRight(.typeIt)) }
        case .snapIt:
            SnapItStartView(close: close, sources: sources)
        }
    }

    @ViewBuilder private func page(_ step: Step) -> some View {
        switch step {
        case .photo:
            SnapItPhotoView(
                plate: plate,
                sources: sources,
                typeInstead: { steps.append(.typeIt) },
                estimated: { steps.append(.lookRight(.snapIt)) }
            )
        case .allowCamera:
            AllowCameraView(next: askForCamera)
        case .cameraOff:
            // Changing a photo keeps the back arrow, so the photo that's there isn't lost.
            CameraOffView(close: steps.first == .photo ? nil : close) { showsPhotos = true }
        case .typeIt:
            TypeItView(typed: $typed) { steps.append(.lookRight(.typeIt)) }
        case .lookRight(let way):
            LookRightView(food: food, way: way, save: close) { total, foods in
                steps.append(.enterTotal(total, words: way == .typeIt ? typed : foods))
            }
        case .enterTotal(let total, let words):
            EnterTotalView(total: total, words: words, save: close)
        }
    }

    // MARK: Photos

    private var sources: PhotoSources {
        PhotoSources(library: { showsPhotos = true }, camera: takePhoto, files: { showsFiles = true })
    }

    private func takePhoto() {
        switch Camera.access {
        case .authorized: openCamera()
        case .notDetermined: steps.append(.allowCamera)
        default: steps.append(.cameraOff)
        }
    }

    /// iPhone's own question. After a no, the other ways to add a photo still work.
    private func askForCamera() {
        Task {
            if await Camera.askForAccess() { openCamera() } else { steps.removeAll { $0 == .allowCamera } }
        }
    }

    private func openCamera() {
        if Camera.works { showsCamera = true } else { load { UIImage(resource: .samplePlate).fitted() } }
    }

    /// Takes away "Allow camera access" and "Camera is off" while the camera or a picker covers them.
    /// That way the photo always slides in from the first page.
    private func closeCameraPages() {
        withTransaction(\.disablesAnimations, true) { steps.removeAll { $0 == .allowCamera || $0 == .cameraOff } }
    }

    private func useTakenPhoto() {
        guard let photo = takenPhoto else { return }
        takenPhoto = nil
        load { photo.fitted() }
    }

    private func loadChosenPhoto() {
        guard let item = chosenPhoto else { return }
        chosenPhoto = nil // So the same photo can be chosen again
        load(slidesAfter: pickerCloses) {
            guard let data = try? await item.loadTransferable(type: Data.self) else { return nil }
            return UIImage.fitted(from: data)
        }
    }

    private func load(_ file: URL) {
        load(slidesAfter: pickerCloses) {
            // Files outside the app need asking for, every time.
            let isAllowed = file.startAccessingSecurityScopedResource()
            defer { if isAllowed { file.stopAccessingSecurityScopedResource() } }
            guard let data = try? Data(contentsOf: file) else { return nil }
            return UIImage.fitted(from: data)
        }
    }

    /// Makes room for the new photo right away, and shows it as soon as it's ready.
    /// The first photo slides in on its own page. After that, a new one takes its place there.
    private func load(slidesAfter wait: Double = 0, _ read: @escaping @Sendable () async -> UIImage?) {
        closeCameraPages()
        loading?.cancel()
        let isFirst = steps.first != .photo
        if isFirst { plate.startOver() } else { plate.makeRoom() }

        loading = Task {
            async let photo = Task.detached { [extraWait] in
                if extraWait > 0 { try? await Task.sleep(for: .seconds(extraWait)) }
                return await read()
            }.value
            if isFirst {
                try? await Task.sleep(for: .seconds(wait))
                guard !Task.isCancelled else { return }
                steps = [.photo]
            }
            let ready = await photo
            guard !Task.isCancelled else { return }
            withAnimation(.easeOut(duration: 0.3)) { plate.show(ready) }
            if plate.photo == nil { steps = [] } // It couldn't be read, and there's no other one to go back to
        }
    }
}

#Preview {
    Color.white.sheet(isPresented: .constant(true)) { LogMealSheet(way: .snapIt, food: .friedEgg, close: {}) }
}
