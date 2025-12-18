import SwiftUI
import SwiftUICore

// CurrentAffairsItemView embedded
struct CurrentAffairsItemView: View {
    let item: CurrentAffairs
    
    var body: some View {
        VStack(spacing: 8) {
            AsyncImage(url: URL(string: item.imageUrl)) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 130, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } placeholder: {
                Color.gray.opacity(0.2)
                    .frame(width: 130, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(ProgressView())
            }
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.blue.opacity(0.2), lineWidth: 1)
            )
            
            Text(formatDateToMarathi(item.date))
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.black)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.8))
                .cornerRadius(8)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(width: 130)
        .background(Color(red: 242/255, green: 240/255, blue: 255/255))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
    
    private func formatDateToMarathi(_ dateStr: String) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        inputFormatter.locale = Locale(identifier: "en_US")
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "dd MMMM yyyy"
        outputFormatter.locale = Locale(identifier: "mr_IN")
        
        if let date = inputFormatter.date(from: dateStr) {
            return outputFormatter.string(from: date)
        }
        return dateStr
    }
}
