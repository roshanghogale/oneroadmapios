import SwiftUI
import SwiftUICore

// StudentUpdateItemView embedded
struct StudentUpdateItemView: View {
    let item: StudentUpdateItem
    
    var body: some View {
        VStack(spacing: 16) {
            AsyncImage(url: URL(string: item.imageUrl)) { image in
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: 320, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            } placeholder: {
                Color.gray.opacity(0.2)
                    .frame(width: 320, height: 180)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(ProgressView())
            }
        }
        .frame(width: 320)
        .background(Color(red: 242/255, green: 240/255, blue: 255/255))
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
