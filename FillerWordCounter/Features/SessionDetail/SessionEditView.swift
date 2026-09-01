import SwiftData
import SwiftUI

struct SessionEditView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var viewModel: SessionDetailViewModel

    var body: some View {
        NavigationStack {
            Form {
                Section("Session") {
                    TextField("Session name", text: $viewModel.editName)
                }

                Section("Tags") {
                    if viewModel.tags.isEmpty {
                        Text("No tags yet.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.tags, id: \.id) { tag in
                            Button {
                                viewModel.toggleTag(tag)
                            } label: {
                                HStack {
                                    Text(tag.name)
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    if viewModel.editTagIDs.contains(tag.id) {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.accent)
                                    }
                                }
                            }
                        }
                    }

                    HStack {
                        TextField("New tag", text: $viewModel.newTagName)
                        Button("Add", systemImage: "plus") {
                            viewModel.addTag(modelContext: modelContext)
                        }
                        .disabled(!viewModel.canAddTag)
                    }
                }
            }
            .navigationTitle("Edit Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        viewModel.cancelEditing()
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        viewModel.saveEdits(modelContext: modelContext)
                        dismiss()
                    }
                }
            }
        }
    }
}
