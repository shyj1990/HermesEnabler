import SwiftUI
import WatchKit

struct WatchFacesView: View {
    let model: ContentModel

    // Physical pixel size of this display, e.g. 416 x 496 on 46 mm models.
    private var physicalPixels: CGSize {
        let device = WKInterfaceDevice.current()
        return CGSize(width: Int((device.screenBounds.size.width * device.screenScale).rounded()),
                      height: Int((device.screenBounds.size.height * device.screenScale).rounded()))
    }

    private var isFortySixMillimeterClass: Bool {
        physicalPixels == CGSize(width: 416, height: 496)
    }

    var body: some View {
        List {
            Section {
                Toggle("Hermès", isOn: Binding(get: { model.hermesEnabled }, set: { model.perform(.hermes($0)) }))
                Toggle("Ultra Faces", isOn: Binding(get: { model.ultraFacesEnabled }, set: { model.perform(.ultraFaces($0)) }))
            } footer: {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Restart Carousel after changing a face capability.")
                    Text("If you enable Ultra Faces, you won't be able to use the Hermès Faubourg Party face.")
                }
            }
            if BQSupportsLargerUltraFaceLayout() {
                Section {
                    if model.ultraFacesEnabled {
                        Picker("Ultra Face Layout", selection: Binding(
                            get: { model.ultraFaceClass },
                            set: { if $0 != model.ultraFaceClass { model.perform(.ultraFaceClass($0)) } }
                        )) {
                            Text("Class 29").tag(29)
                            Text("Class 38").tag(38)
                        }
                    } else {
                        LabeledContent("Ultra Face Layout", value: "Not Active")
                    }
                } footer: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("A larger layout may not fit your screen and may affect other faces and complications. Changes apply immediately; restart the watch to reload them.")
                        if isFortySixMillimeterClass {
                            Text("On this 46 mm display, Class 29 can leave a thin duplicated strip on the right edge, and Class 38 keeps Ultra faces closest to their intended design. For the best Ultra face fit, pick Class 38 and set Screen Resolution to Ultra · 49 mm (410 × 502) in Display & Controls. Restore the original resolution to go back.")
                        }
                    }
                }
            }
        }
        .navigationTitle("Watch Faces")
    }
}
