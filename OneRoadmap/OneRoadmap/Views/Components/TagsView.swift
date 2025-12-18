import SwiftUI
import SwiftUICore

// TagsView for displaying tags at the bottom
struct TagsView: View {
    let tags: [[String: String]] = [
        ["text": "करिअर रोडमॅप", "borderColor": "#F57C00"],
        ["text": "निकाल & प्रवेशपत्र", "borderColor": "#1976D2"],
        ["text": "महाराष्ट्र जॉब", "borderColor": "#FFB300"],
        ["text": "बँकिंग जॉब", "borderColor": "#388E3C"],
        ["text": "सरकारी जॉब", "borderColor": "#C2185B"],
        ["text": "खाजगी जॉब", "borderColor": "#26A69A"]
    ]

    var body: some View {
        VStack(spacing: 12) {
            Text("Impotant Categories")
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(.black)
                .padding(.horizontal, 16)
                .padding(.top, 24)

            HStack(spacing: 12) {
                ForEach(tags.prefix(3), id: \.self) { tag in
                    Text(tag["text"] ?? "")
                        .font(.system(size: 14))
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 4)
                        .background(Color.white)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: tag["borderColor"] ?? "#000000"), lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity)

            HStack(spacing: 12) {
                ForEach(tags.dropFirst(3), id: \.self) { tag in
                    Text(tag["text"] ?? "")
                        .font(.system(size: 14))
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 4)
                        .background(Color.white)
                        .cornerRadius(8)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(Color(hex: tag["borderColor"] ?? "#000000"), lineWidth: 1)
                        )
                }
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 16)
            .frame(maxWidth: .infinity)
        }
    }
}

