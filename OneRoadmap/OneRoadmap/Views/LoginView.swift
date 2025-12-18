import SwiftUI
import Combine
import CloudKit

struct LoginView: View {
    @State private var name: String = ""
    @State private var gender: String = ""
    @State private var studyMaterial: String = "Select Study Material"
    @State private var degree: String = "Select Degree"
    @State private var twelfth: String = "Select 12th Stream"
    @State private var postGraduation: String = "Select Post Graduation"
    @State private var district: String = "Select District"
    @State private var taluka: String = "Select Taluka"
    @State private var currentAffairs: String = ""
    @State private var jobs: String = ""
    @State private var ageGroup: String = "Select Age Group"
    @State private var showAlert: Bool = false
    @State private var alertMessage: String = ""
    @State private var talukaOptions: [String] = ["Select Taluka"]
    
    @AppStorage("isLoggedIn") private var isLoggedIn: Bool = false
    @AppStorage("isDataSaved") private var isDataSaved: Bool = false
    @AppStorage("userId") private var userId: String = ""
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    Text("Welcome Back !")
                        .font(.custom("NotoSans-Medium", size: 32))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 42)
                    
                    Text("तुम्हाला योग्य नोटिफिकेशन मिळावे - त्यासाठी हि स्टेप महत्वाची")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .foregroundColor(.gray)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.trailing, 76)
                        .padding(.top, 4)
                    
                    Text("आपले नाव प्रविष्ट करा")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 16)
                    
                    ZStack(alignment: .leading) {
                        TextField("नाव आणि आडनाव", text: $name)
                            .padding(.leading, 42)
                            .padding(.vertical, 12)
                            .frame(maxWidth: .infinity)
                            .background(
                                RoundedRectangle(cornerRadius: 32)
                                    .fill(.white)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 32)
                                            .stroke(.gray, lineWidth: 1)
                                    )
                            )
                            .padding(.horizontal, 12)
                            .padding(.top, 4)
                        
                        Image(systemName: "person.fill")
                            .foregroundColor(.gray)
                            .padding(.leading, 20)
                            .padding(.top, 4)
                    }
                    
                    Text("लिंग")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    HStack(spacing: 16) {
                        RadioButton(text: "पुरुष", isSelected: gender == "पुरुष") {
                            gender = "पुरुष"
                        }
                        RadioButton(text: "स्त्री", isSelected: gender == "स्त्री") {
                            gender = "स्त्री"
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    
                    Text("फ्री स्टडी मटेरियल कोणत्या भरतीची पाहिजेत ?")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    CustomPicker(label: "फ्री स्टडी मटेरियल", selection: $studyMaterial, options: Constants.studyMaterialOptions)
                        .padding(.top, 4)
                    
                    Text("डिग्री")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    CustomPicker(label: "डिग्री", selection: $degree, options: Constants.degreeOptions)
                        .padding(.top, 4)
                    
                    Text("बारावी कशा मध्ये झाली ?")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    CustomPicker(label: "बारावी", selection: $twelfth, options: Constants.twelfthOptions)
                        .padding(.top, 4)
                    
                    Text("पोस्ट ग्रॅज्युएशन")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    CustomPicker(label: "पोस्ट ग्रॅज्युएशन", selection: $postGraduation, options: Constants.postGraduationOptions)
                        .padding(.top, 4)
                    
                    Text("जिल्हा")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    CustomPicker(label: "जिल्हा", selection: $district, options: Constants.districts)
                        .padding(.top, 4)
                        .onChange(of: district) { _, newValue in
                            talukaOptions = Constants.talukaMap[newValue] ?? ["Select Taluka"]
                            taluka = "Select Taluka"
                        }
                    
                    Text("तालुका")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    CustomPicker(label: "तालुका", selection: $taluka, options: talukaOptions)
                        .padding(.top, 4)
                        .disabled(district == "Select District")
                        .opacity(district == "Select District" ? 0.5 : 1.0)
                    
                    Text("करंट अफेअर्स PDF पाहिजेत ?")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    HStack(spacing: 16) {
                        RadioButton(text: "हो", isSelected: currentAffairs == "हो") {
                            currentAffairs = "हो"
                        }
                        RadioButton(text: "नाही", isSelected: currentAffairs == "नाही") {
                            currentAffairs = "नाही"
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    
                    Text("दहावी, बारावी आधारित जॉब पाहिजेत ?")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    HStack(spacing: 16) {
                        RadioButton(text: "हो", isSelected: jobs == "हो") {
                            jobs = "हो"
                        }
                        RadioButton(text: "नाही", isSelected: jobs == "नाही") {
                            jobs = "नाही"
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 4)
                    
                    Text("योग्य Age ग्रुप निवडा ?")
                        .font(.custom("NotoSans-Regular", size: 16))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 16)
                        .padding(.top, 8)
                    
                    CustomPicker(label: "वय ग्रुप", selection: $ageGroup, options: Constants.ageGroupOptions)
                        .padding(.top, 4)
                    
                    Button(action: {
                        saveUserDetails()
                    }) {
                        Text("सबमिट करा")
                            .font(.custom("NotoSans-Regular", size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(.blue)
                            .cornerRadius(8)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)
                }
            }
            .navigationDestination(isPresented: $isDataSaved) {
                EmptyView() // Stub for preview
            }
            .alert(isPresented: $showAlert) {
                Alert(title: Text("Message"), message: Text(alertMessage), dismissButton: .default(Text("OK")))
            }
            .onAppear {
                if isLoggedIn && isDataSaved && isUserDataComplete() {
                    isDataSaved = true
                }
            }
        }
    }
    
    private func isUserDataComplete() -> Bool {
        return !userId.isEmpty &&
               !name.isEmpty &&
               !gender.isEmpty &&
               studyMaterial != "Select Study Material" &&
               degree != "Select Degree" &&
               twelfth != "Select 12th Stream" &&
               postGraduation != "Select Post Graduation" &&
               district != "Select District" &&
               taluka != "Select Taluka" &&
               !currentAffairs.isEmpty &&
               !jobs.isEmpty &&
               ageGroup != "Select Age Group"
    }
    
    private func saveUserDetails() {
        if name.isEmpty || gender.isEmpty ||
           studyMaterial == "Select Study Material" || degree == "Select Degree" ||
           twelfth == "Select 12th Stream" || postGraduation == "Select Post Graduation" ||
           district == "Select District" || taluka == "Select Taluka" ||
           currentAffairs.isEmpty || jobs.isEmpty || ageGroup == "Select Age Group" {
            alertMessage = "Please fill all fields!"
            showAlert = true
            return
        }
        
        // Generate userId if not set
        if userId.isEmpty {
            userId = UUID().uuidString
            isLoggedIn = true
        }
        
        // Use the user data
        let _ = User(
            userId: userId,
            name: name,
            gender: gender,
            studyMaterial: studyMaterial,
            degree: degree,
            twelfth: twelfth,
            postGraduation: postGraduation,
            district: district,
            taluka: taluka,
            currentAffairs: currentAffairs,
            jobs: jobs,
            ageGroup: ageGroup
        )
        
        // Save to UserDefaults
        UserDefaults.standard.set(userId, forKey: "userId")
        UserDefaults.standard.set(name, forKey: "userName")
        UserDefaults.standard.set(gender, forKey: "gender")
        UserDefaults.standard.set(studyMaterial, forKey: "studyMaterial")
        UserDefaults.standard.set(degree, forKey: "degree")
        UserDefaults.standard.set(twelfth, forKey: "twelfth")
        UserDefaults.standard.set(postGraduation, forKey: "postGraduation")
        UserDefaults.standard.set(district, forKey: "district")
        UserDefaults.standard.set(taluka, forKey: "taluka")
        UserDefaults.standard.set(currentAffairs, forKey: "currentAffairs")
        UserDefaults.standard.set(jobs, forKey: "jobs")
        UserDefaults.standard.set(ageGroup, forKey: "ageGroup")
        UserDefaults.standard.set(true, forKey: "isDataSaved")
        UserDefaults.standard.set(true, forKey: "isLoggedIn")
        
        alertMessage = "User saved successfully!"
        showAlert = true
        isDataSaved = true
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView()
            .previewDevice("iPhone 14 Pro")
    }
}
