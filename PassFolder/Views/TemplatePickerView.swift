import SwiftUI

struct TemplatePickerView: View {
    @Binding var selectedTheme: PassTheme

    private let columns = [
        GridItem(.adaptive(minimum: 96), spacing: 10)
    ]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(PassTheme.allCases) { theme in
                Button {
                    selectedTheme = theme
                } label: {
                    VStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(theme.gradient)
                            .frame(height: 42)
                            .overlay(alignment: .topTrailing) {
                                if selectedTheme == theme {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.white, .tint)
                                        .padding(5)
                                }
                            }

                        Text(theme.displayName)
                            .font(.caption)
                            .foregroundStyle(.primary)
                            .lineLimit(1)
                    }
                    .padding(8)
                    .background(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(selectedTheme == theme ? Color.accentColor : Color(.separator), lineWidth: selectedTheme == theme ? 2 : 1)
                    )
                }
                .buttonStyle(.plain)
                .accessibilityLabel(theme.displayName)
            }
        }
        .padding(.vertical, 4)
    }
}
