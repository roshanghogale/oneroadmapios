import SwiftUI

struct JobCardView: View {
    let icon: String
    let background: String
    let postCount: String
    let title: String
    
    var body: some View {
        ZStack {
            Image(background)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: (UIScreen.main.bounds.width - 48) / 3, height: 160)
                .cornerRadius(18)
                .clipped()
            
            VStack(alignment: .leading, spacing: 6) {
                Image(icon)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 30, height: 30)
                    .padding(.leading, 8)
                    .padding(.top, 12)
                Text(postCount)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.leading, 8)
                Text("job available")
                    .font(.system(size: 12))
                    .foregroundColor(.white)
                    .padding(.leading, 8)
                ZStack {
                    Color.white
                        .cornerRadius(8)
                    Text(title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.black)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                }
                .frame(maxHeight: 36)
                .padding(.horizontal, 8)
                .padding(.bottom, 2)
            }
            .frame(width: (UIScreen.main.bounds.width - 48) / 3)
        }
        .frame(width: (UIScreen.main.bounds.width - 48) / 3, height: 160)
        .padding(.bottom, 2)
        .shadow(radius: 6)
    }
}
