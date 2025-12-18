import SwiftUI
import SwiftUICore

// Reusable view for free material sections
struct FreeMaterialSectionView: View {
    let title: String
    let subtitle: String
    let subtitleColor: Color
    let borderColor: Color
    let seeAllAction: () -> Void
    let items: [StudentUpdateItem]

    var body: some View {
        // Main container using ZStack to layer elements
        ZStack(alignment: .topLeading) {
            // Vertical stack for the main content layout
            VStack(alignment: .leading, spacing: 8) {
                // Header with title, subtitle, and free label in a horizontal layout
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(title)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.black)
                        Text(subtitle)
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(subtitleColor)
                    }
                    Spacer()
                    Image("free_lable")
                        .resizable()
                        .frame(width: 90, height: 90)
                        .padding(.top, -8)
                        .padding(.trailing, -16)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                // Horizontal scrollable list of items
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 16) {
                        ForEach(items) { item in
                            StudentUpdateItemView(item: item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(subtitleColor.opacity(0.1))
                    .cornerRadius(12)
                }
                .frame(height: 180)

                Spacer() // Pushes content up, reserving space for the "See All" button below

                // See All button at bottom-right corner, below the items list
                HStack{
                    Spacer()
                    Button(action: seeAllAction) {
                        Text("See All")
                            .font(.system(size: 16))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(subtitleColor)
                            .cornerRadius(6)
                    }
                    .padding(.bottom, 16) // Matched Android bottom padding
                    .padding(.trailing, 16) // Flush with right edge
                    .zIndex(1) // Ensure it stays above other content
                    .alignmentGuide(.bottom) { d in d[.bottom] } // Explicitly align to the bottom
                    .alignmentGuide(.trailing) { d in d[.trailing] } // Explicitly align to the trailing edge
                }
            }
            .background(Color.white)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(borderColor, style: StrokeStyle(lineWidth: 2, dash: [5]))
            )
            .padding(.horizontal, 8)
            .padding(.vertical, 8) // Reduced vertical padding to compact layout
        }
    }
}
