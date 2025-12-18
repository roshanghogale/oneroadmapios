import SwiftUI
import FirebaseFirestore
import Combine

struct JobDetailsView: View {
    let jobId: String
    @State private var job: RecentItem?
    @State private var isLoading = true
    @State private var selectedIndex = 0
    @StateObject private var viewModel = StoryViewModel()

    let tabTitles = ["Details", "Free PDF & Link", "Ask Query"]

    @ViewBuilder
    func tabButton(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundColor(isSelected ? .white : Color(hex: "#4B3EFA"))
                .padding(.vertical, 10)
                .padding(.horizontal, 18)
                .background(
                    Group {
                        if isSelected {
                            LinearGradient(gradient: Gradient(colors: [Color(hex: "#4B3EFA"), Color(hex: "#8F00FF")]), startPoint: .leading, endPoint: .trailing)
                        } else {
                            Color.white
                        }
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color(hex: "#4B3EFA"), lineWidth: 2)
                )
                .cornerRadius(20)
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Top Banner Image
            Image("job_detail_top")
                .resizable()
                .scaledToFill()
                .frame(height: 262)
                .clipped()

            if isLoading {
                ProgressView("Loading...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let job = job {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0) {
                        // Tab Buttons
                        HStack(spacing: 12) {
                            ForEach(0..<3) { i in
                                tabButton(title: tabTitles[i], isSelected: selectedIndex == i) {
                                    withAnimation { selectedIndex = i }
                                }
                            }
                        }
                        .padding(.top, 12)
                        .padding(.bottom, 8)
                        .frame(maxWidth: .infinity)

                        // Card (only one visible at a time)
                        ZStack {
                            if selectedIndex == 0 {
                                Card1(job: job)
                            } else if selectedIndex == 1 {
                                Card2(job: job)
                            } else if selectedIndex == 2 {
                                Card3()
                            }
                        }
                        .animation(.easeInOut, value: selectedIndex)
                        .padding(.top, 0)
                        // Remove .frame(minHeight: 0, maxHeight: .infinity, alignment: .top)

                        // Dots below the card
                        HStack(spacing: 8) {
                            ForEach(0..<3) { i in
                                Circle()
                                    .fill(i == selectedIndex ? Color(hex: "#4B3EFA") : Color.gray.opacity(0.3))
                                    .frame(width: 8, height: 8)
                            }
                        }
                        .padding(.vertical, 16)

                        // Recently Opened Items Horizontal List
                        if !viewModel.recentlyOpenedItems.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Recently Opened")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundColor(.black)
                                    .padding(.leading, 20)
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(viewModel.recentlyOpenedItems) { item in
                                            RecentlyOpenedItemView(item: item)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                }
                                .frame(height: 170)
                            }
                            .padding(.top, 8)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .top)
                }
            } else {
                Text("Job not found.")
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .edgesIgnoringSafeArea(.top)
        .onAppear {
            fetchJob()
            viewModel.loadRecentlyOpenedItems()
        }
    }

    private func fetchJob() {
        Firestore.firestore()
            .collection("jobUpdate")
            .document(jobId)
            .getDocument { snap, err in
                defer { isLoading = false }
                if let err = err {
                    print(err); return
                }
                guard let snap = snap, snap.exists,
                      let item = try? snap.data(as: RecentItem.self) else { return }
                self.job = item
            }
    }
}

#Preview {
    JobDetailsView(jobId: "LO7far1P4VBy5FumwarF")
}

// MARK: — Card 1 (Details)
struct Card1: View {
    let job: RecentItem
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let details = job.details, !details.isEmpty {
                Text(details)
                    .font(.system(size: 16))
                    .foregroundColor(.black)
            } else {
                Text("No details available.")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
            }
        }
        .padding(20)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(
                    LinearGradient(gradient: Gradient(colors: [Color(hex: "#4B3EFA"), Color(hex: "#8F00FF")]), startPoint: .leading, endPoint: .trailing),
                    lineWidth: 2
                )
        )
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: — Card 2 (Free PDF & Link)
struct Card2: View {
    let job: RecentItem
    // Dummy links and note if missing
    var applyLink: String { job.applicationLink ?? "https://dummy.apply.link" }
    var notificationPDF: String { job.pdfUrl ?? "https://dummy.notification.pdf" }
    var selectionPDF: String { "https://dummy.selection.pdf" }
    var syllabusPDF: String { "https://dummy.syllabus.pdf" }
    var note: String { (job.note?.isEmpty == false ? job.note! : "NOTE- फॉर्म ची लिंक केवळ लँडस्केप मोड मध्येच ओपन होईल, त्यामुळे लिंक ओपन करण्यासाठी ऑटो रोटेशन चालू कराल") }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Top row: blue and white/blue pill buttons
            HStack(spacing: 12) {
                PillButton(title: "अर्जाची लिंक", icon: "link", bgColor: Color(hex: "#2563eb"), fgColor: .white, url: applyLink)
                PillButton(title: "नोटिफिकेशन PDF", icon: "doc.text", bgColor: .white, fgColor: Color(hex: "#2563eb"), url: notificationPDF, borderColor: Color(hex: "#2563eb"))
            }
            // Green checkmark and message
            HStack(spacing: 8) {
                Image(systemName: "checkmark.seal.fill")
                    .foregroundColor(Color(hex: "#219653"))
                Text("Free Resources For Better Understand")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(Color(hex: "#219653"))
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .background(Color.green.opacity(0.08))
            .cornerRadius(10)
            // Bottom section: light green container with dashed border
            VStack(spacing: 12) {
                PillButton(title: "सिलेक्शन PDF", icon: "doc.richtext", bgGradient: [Color(hex: "#4B3EFA"), Color(hex: "#8F00FF")], fgColor: .white, url: selectionPDF)
                PillButton(title: "अभ्यासक्रम PDF", icon: "doc.plaintext", bgColor: .black, fgColor: .white, url: syllabusPDF)
            }
            .padding(16)
            .background(Color(hex: "#E8F5E9"))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(style: StrokeStyle(lineWidth: 2, dash: [8]))
                    .foregroundColor(Color(hex: "#219653"))
            )
            .cornerRadius(16)
            // Note
            Text(note)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.gray)
                .padding(.top, 8)
        }
        .padding(20)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(style: StrokeStyle(lineWidth: 2, dash: [8]))
                .foregroundColor(Color(hex: "#219653"))
        )
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: — Card 3 (Ask Query)
struct Card3: View {
    var body: some View {
        VStack(spacing: 20) {
            Text("तुमचे या जॉब पोस्ट बद्दल काही प्रश्न असल्यास –\nतुम्ही Query पोस्ट करू शकता 😊")
                .font(.system(size: 15))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
            Button {
                // Navigate to AskQueryView
            } label: {
                Text("Ask New Query")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 48)
                    .background(LinearGradient(gradient: Gradient(colors: [Color(hex: "#4B3EFA"), Color(hex: "#8F00FF")]), startPoint: .leading, endPoint: .trailing))
                    .cornerRadius(24)
            }
        }
        .padding(20)
        .background(Color.white)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color(hex: "#4B3EFA"), lineWidth: 2)
        )
        .cornerRadius(18)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: — PillButton (for Card2)
struct PillButton: View {
    let title: String
    let icon: String
    var bgColor: Color? = nil
    var bgGradient: [Color]? = nil
    var fgColor: Color = .white
    let url: String
    var borderColor: Color? = nil
    var body: some View {
        Group {
            if let urlObj = URL(string: url) {
                Link(destination: urlObj) {
                    HStack(spacing: 8) {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .medium))
                        Text(title)
                            .font(.system(size: 16, weight: .bold))
                    }
                    .foregroundColor(fgColor)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(
                        Group {
                            if let gradient = bgGradient {
                                LinearGradient(gradient: Gradient(colors: gradient), startPoint: .leading, endPoint: .trailing)
                            } else {
                                (bgColor ?? Color.blue)
                            }
                        }
                    )
                    .cornerRadius(22)
                    .overlay(
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(borderColor ?? .clear, lineWidth: borderColor != nil ? 2 : 0)
                    )
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .medium))
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                }
                .foregroundColor(fgColor)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(
                    Group {
                        if let gradient = bgGradient {
                            LinearGradient(gradient: Gradient(colors: gradient), startPoint: .leading, endPoint: .trailing)
                        } else {
                            (bgColor ?? Color.blue)
                        }
                    }
                )
                .cornerRadius(22)
                .overlay(
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(borderColor ?? .clear, lineWidth: borderColor != nil ? 2 : 0)
                )
            }
        }
    }
}

// MARK: — Card Container
struct CardContainer<Content: View>: View {
    let headerHex: String
    let content: Content

    init(headerHex: String, @ViewBuilder content: () -> Content) {
        self.headerHex = headerHex
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .top) {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)

            VStack { 
                Spacer().frame(height: 12)
                content 
            }

            Rectangle()
                .fill(Color(hex: headerHex))
                .frame(height: 12)
                .cornerRadius(12, corners: [.topLeft, .topRight])
        }
        .padding(.horizontal, 20)
    }
}

// MARK: — Action Button
struct ActionButton: View {
    let title: String
    let icon: String
    let urlString: String?
    let bgColor: Color

    var body: some View {
        Group {
            if let str = urlString, let url = URL(string: str) {
                Link(destination: url) {
                    HStack(spacing: 8) {
                        Image(systemName: icon)
                            .font(.system(size: 14))
                        
                        Text(title)
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .background(bgColor)
                    .cornerRadius(12)
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: icon)
                        .font(.system(size: 14))
                    
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.5), lineWidth: 1)
                )
            }
        }
    }
}

// MARK: — CustomRoundedCorner & Extension
fileprivate struct CustomRoundedCorner: Shape {
    var radius: CGFloat
    var corners: UIRectCorner

    func path(in rect: CGRect) -> Path {
        Path(UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        ).cgPath)
    }
}

extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(CustomRoundedCorner(radius: radius, corners: corners))
    }
}

