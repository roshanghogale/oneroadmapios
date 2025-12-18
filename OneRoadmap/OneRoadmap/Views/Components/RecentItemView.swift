import SwiftUI
import SwiftUICore

struct RecentItemView: View {
    let item: RecentItem
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Text(item.timeAgo ?? "N/A")
                    .font(.system(size: 10))
                    .foregroundColor(.blue)
                    .padding(.top, 4)
                    .padding(.trailing, 16)
            }
            .frame(height: 25)
            
            HStack(alignment: .center, spacing: 8) {
                AsyncImage(url: URL(string: item.iconUrl)) { image in
                    image
                        .resizable()
                        .scaledToFit()
                        .frame(width: 50, height: 50)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } placeholder: {
                    ProgressView()
                }
                .padding(.bottom, 26)
                .padding(.leading, 12)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(item.title)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.black)
                        .lineLimit(2)
                    
                    Rectangle()
                        .fill(.gray)
                        .frame(height: 0.5)
                        .padding(.horizontal, 0)
                    
                    HStack(spacing: 0) {
                        Text(item.formattedSalary())
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(
                                RoundedRectangle(cornerRadius: 4)
                                    .stroke(.gray, lineWidth: 1)
                                    .background(.white)
                            )
                            .padding(.leading, 0)
                            .padding(.trailing, 4)
                        
                        Spacer()
                        
                        Text("Last Date: \(item.formattedLastDate())")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.blue)
                            .fixedSize(horizontal: true, vertical: false)
                        
                        Spacer()
                        
                        Button(action: {}) {
                            Text("Apply")
                                .font(.system(size: 14))
                                .foregroundColor(.white)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 3)
                        }
                        .background(.purple)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal, 0)
                    .padding(.bottom, 12)
                }
                .padding(.leading, 0)
                .padding(.trailing, 12)
            }
        }
        .frame(width: UIScreen.main.bounds.width - 32, height: 120)
        .background(.white)
        .cornerRadius(12)
        .shadow(radius: 4)
    }
}

#Preview {
    RecentItemView(item: RecentItem(
        id: "1",
        title: "Junior Software Engineer - SwiftUI",
        salary: 45000,
        lastDate: "31/07/25",
        timeAgo: "2h ago",
        iconUrl: "https://via.placeholder.com/50",
        pdfUrl: nil,
        timestamp: Date(),
        mainCategory: "IT",
        secondaryCategory: "Mobile Development",
        subCategory: "iOS"
    ))
}

