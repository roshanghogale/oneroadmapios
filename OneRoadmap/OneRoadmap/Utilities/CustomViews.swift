import SwiftUI

struct RadioButton: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                    .foregroundColor(Color.gray)
                Text(text)
                    .font(.custom("NotoSans-Regular", size: 16))
                    .foregroundColor(Color.gray)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.gray, lineWidth: 1)
                    .background(Color.white)
            )
        }
    }
}

struct CustomPicker: View {
    let label: String
    @Binding var selection: String
    let options: [String]
    
    var body: some View {
        Picker(label, selection: $selection) {
            ForEach(options, id: \.self) { option in
                Text(option)
                    .font(.custom("NotoSans-Regular", size: 18)) // Increased text size
                    .tag(option)
            }
        }
        .pickerStyle(.menu)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
        .background(
            RoundedRectangle(cornerRadius: 32)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 32)
                        .stroke(Color.gray, lineWidth: 1)
                )
        )
        .contentShape(Rectangle()) // Ensure full tappable area
        .padding(.horizontal, 16)
    }
}
