import SwiftUI

/// Choose a line. MVP: single option "L train".
struct LinePickerView: View {
    var onSelect: (Line) -> Void

    private static let lTrain = LineDataLoader.loadLTrain()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button {
                        onSelect(LinePickerView.lTrain)
                    } label: {
                        HStack {
                            Text("L")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .frame(width: 44, height: 44)
                                .background(Color.gray)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 2) {
                                Text("L train")
                                    .font(.headline)
                                Text("14 St–Canarsie Local")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                } header: {
                    Text("Subway lines")
                } footer: {
                    Text("More lines coming soon. MVP supports the L train.")
                }
            }
            .navigationTitle("Choose line")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    LinePickerView(onSelect: { _ in })
}
