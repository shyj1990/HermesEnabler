import SwiftUI

struct ResolutionOptionsView: View {
    let model: ContentModel

    // The Ultra 49 mm canvas is only offered while Ultra Faces are enabled;
    // BQSetScreenResolution rejects it otherwise.
    private var visiblePresets: [ContentModel.ResolutionPreset] {
        ContentModel.resolutionPresets.filter { $0.width != ContentModel.ultraCanvasPresetWidth || model.ultraFacesEnabled }
    }

    var body: some View {
        List {
            Section("Current Reported Size") {
                Text(model.screenWidth > 0 ? "\(model.screenWidth) × \(model.screenHeight) pixels" : LocalizedStringKey("Could not read dimensions"))
                if model.resolutionOverridden {
                    Button("Restore Original Size") { model.perform(.resolution(0, 0)) }
                }
            }
            Section("Presets") {
                ForEach(visiblePresets) { preset in
                    Button { model.perform(.resolution(preset.width, preset.height)) } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            selectionRow(preset.title, selected: model.screenWidth == preset.width && model.screenHeight == preset.height)
                            Text("\(preset.width) × \(preset.height) px")
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            if model.ultraFacesEnabled {
                Section {
                    Text("The Ultra · 49 mm canvas (410 × 502) matches the design size of the Ultra face assets. On 46 mm screens (416 × 496) it removes the duplicated strip on the right edge reported with layout Class 29, and with layout Class 38 it keeps the bottom of Ultra faces inside the face's safe margin. Non-Ultra faces can look slightly different on this canvas; restore the original size to go back.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Text("Changes the MobileGestalt reported dimensions, not physical pixels. A different size can clip watchOS content. Restart the watch after applying; restore the original size if the layout worsens.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .navigationTitle("Screen Resolution")
        .disabled(!model.hasBackup)
    }
}
