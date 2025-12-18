import SwiftUI

struct CareerRoadmapItemView: View {
    let item: CareerRoadmap
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            AsyncImage(url: URL(string: item.imageUrl)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 160, height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .clipped()
            } placeholder: {
                Color.gray.opacity(0.2)
                    .frame(width: 160, height: 170)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .clipped()
                    .overlay(
                        ProgressView()
                    )
            }
            
            HStack {
                Spacer()
                HStack {
                    Image(systemName: "eye")
                        .foregroundColor(.white)
                        .frame(width: 16, height: 16)
                    Text("\(item.viewCount)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.white)
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 8)
                .background(Color.black.opacity(0.6))
                .cornerRadius(8)
                .padding(.trailing, 8)
                .padding(.top, 28)
            }
            
            VStack {
                Spacer()
                Text(item.title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.black.opacity(0.6))
                    .cornerRadius(8)
                    .padding(.leading, 8)
                    .padding(.bottom, 28)
                    .lineLimit(2)
            }
        }
        .frame(width: 160, height: 170)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(LinearGradient(gradient: Gradient(colors: [.purple.opacity(0.2), .blue.opacity(0.1)]), startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 2)
        )
    }
}
