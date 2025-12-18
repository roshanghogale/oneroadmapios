import SwiftUI
import FirebaseFirestore

struct AskQueryView: View {
    @State private var title: String = ""
    @State private var message: String = ""
    @Environment(\.presentationMode) var presentationMode

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ask a New Query")
                .font(.title2)
                .bold()

            TextField("Enter Title", text: $title)
                .textFieldStyle(RoundedBorderTextFieldStyle())

            TextEditor(text: $message)
                .frame(height: 150)
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gray.opacity(0.4)))
                .padding(.bottom, 20)

            Button(action: submitQuery) {
                Text("Submit Query")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(hex: "226F54"))
                    .foregroundColor(.white)
                    .cornerRadius(12)
            }

            Spacer()
        }
        .padding()
        .navigationTitle("Ask Query")
    }

    private func submitQuery() {
        guard !title.isEmpty, !message.isEmpty else { return }

        let db = Firestore.firestore()
        let data: [String: Any] = [
            "title": title,
            "message": message,
            "timestamp": Timestamp(),
            "userId": "dummy_user_123", // replace with actual user ID
            "likedByUsers": []
        ]

        db.collection("chats").addDocument(data: data) { error in
            if error == nil {
                presentationMode.wrappedValue.dismiss()
            }
        }
    }
}


#Preview {
    AskQueryView()
}
