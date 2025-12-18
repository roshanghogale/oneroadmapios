import SwiftUI
import SwiftUICore

struct RecentlyOpenedItemView: View {
    let item: RecentlyOpenedItem
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                AsyncImage(url: URL(string: item.logoResId)) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 48, height: 48)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } placeholder: {
                    ProgressView()
                }
                .padding(.top, 8)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("शेवटची तारीख")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text(item.lastDate)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.blue)
                }
                .padding(.top, 8)
            }
            .padding(.horizontal, 16)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.type)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                Text(item.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
            }
            .padding(.horizontal, 16)
            
            Rectangle()
                .fill(.gray.opacity(0.6))
                .frame(height: 1)
                .padding(.horizontal, 16)
            
            HStack(spacing: 8) {
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Text("Share Family")
                            .font(.system(size: 16))
                            .foregroundColor(.black)
                        Image(systemName: "phone.fill")
                            .foregroundColor(.gray)
                            .frame(width: 20, height: 20)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.gray, lineWidth: 1)
                        .background(.white)
                )
                
                Spacer()
                
                Button(action: {}) {
                    Text("Apply Now")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                }
                .background(.purple)
                .cornerRadius(16)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 8)
        }
        .frame(width: 300, height: 160)
        .background(.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(
                    LinearGradient(gradient: Gradient(colors: [Color.red, Color.purple]), startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1.5
                )
        )
    }
}

