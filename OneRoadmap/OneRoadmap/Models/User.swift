import Foundation

struct User: Codable {
    var userId: String // Made mutable for UUID assignment
    let name: String
    let gender: String
    let studyMaterial: String
    let degree: String
    let twelfth: String
    let postGraduation: String
    let district: String
    let taluka: String
    let currentAffairs: String
    let jobs: String
    let ageGroup: String
}
