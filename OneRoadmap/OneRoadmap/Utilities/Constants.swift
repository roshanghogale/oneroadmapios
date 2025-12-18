import Foundation

struct Constants {
    static let districts = [
        "Select District", "Ahmednagar", "Akola", "Amravati", "Aurangabad", "Beed",
        "Bhandara", "Buldhana", "Chandrapur", "Dhule", "Gadchiroli", "Gondia",
        "Hingoli", "Jalgaon", "Jalna", "Kolhapur", "Latur", "Mumbai City",
        "Mumbai Suburban", "Nagpur", "Nanded", "Nandurbar", "Nashik", "Osmanabad",
        "Palghar", "Parbhani", "Pune", "Raigad", "Ratnagiri", "Sangli",
        "Satara", "Sindhudurg", "Solapur", "Thane", "Wardha", "Washim", "Yavatmal"
    ]
    
    static let talukaMap: [String: [String]] = [
        "Ahmednagar": ["Select Taluka", "Akole", "Jamkhed", "Kopargaon", "Nagar", "Newasa", "Parner", "Pathardi", "Rahata", "Rahuri", "Sangamner", "Shevgaon", "Shrigonda", "Shrirampur"],
        "Akola": ["Select Taluka", "Akola", "Akot", "Balapur", "Barshitakli", "Murtizapur", "Patur", "Telhara"],
        "Amravati": ["Select Taluka", "Achalpur", "Amravati", "Anjangaon", "Chandurbazar", "Chikhaldara", "Daryapur", "Dhamangaon", "Morshi", "Warud"],
        "Aurangabad": ["Select Taluka", "Aurangabad", "Gangapur", "Kannad", "Khuldabad", "Paithan", "Phulambri", "Sillod", "Soegaon", "Vaijapur"],
        "Beed": ["Select Taluka", "Ambejogai", "Ashti", "Beed", "Georai", "Kaij", "Majalgaon", "Parli", "Patoda", "Shirur", "Wadwani"],
        "Pune": ["Select Taluka", "Baramati", "Bhor", "Daund", "Haveli", "Indapur", "Junnar", "Khed", "Maval", "Mulshi", "Pune City", "Purandar", "Shirur", "Velhe"],
        "Mumbai City": ["Select Taluka", "Mumbai City"],
        "Mumbai Suburban": ["Select Taluka", "Andheri", "Borivali", "Kurla", "Malad", "Goregaon", "Bandra", "Chembur"],
        "Nagpur": ["Select Taluka", "Nagpur City", "Nagpur Rural", "Katol", "Ramtek", "Hingna", "Umred", "Narkhed", "Parseoni", "Saoner", "Kamptee", "Kuhi"]
    ]
    
    static let studyMaterialOptions = ["Select Study Material", "UPSC", "MPSC", "Banking", "SSC"]
    static let degreeOptions = ["Select Degree", "B.A.", "B.Sc.", "B.Com.", "B.Tech.", "Other"]
    static let twelfthOptions = ["Select 12th Stream", "Science", "Commerce", "Arts"]
    static let postGraduationOptions = ["Select Post Graduation", "M.A.", "M.Sc.", "M.Com.", "M.Tech.", "None"]
    static let ageGroupOptions = ["Select Age Group", "18-25", "26-35", "36-45", "46+"]
}
