import Foundation

class NetworkManager {
    static let shared = NetworkManager()
    
    // ⚠️ IMPORTANT: Replace this with your computer's IP address.
    // If you are using the Simulator, you can use "http://127.0.0.1:8000/api"
    // If you are using a PHYSICAL PHONE, use your Mac's IP (e.g., 192.168.1.15)
    private let baseURL = "http://192.168.1.155:8000/api"
    
    // MARK: - Token Storage
    // This saves the Django Token to your phone's memory so it persists even if you close the app.
    private var authToken: String? {
        get {
            UserDefaults.standard.string(forKey: "djangoToken")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "djangoToken")
        }
    }
    
    // MARK: - Login (The Bridge)
    // Sends the Google Token to Django -> Gets back a Django Token
    func login(googleToken: String, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "\(baseURL)/google-login/") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: String] = ["token": googleToken]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            print("Error encoding login body: \(error)")
            completion(false)
            return
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Login network error: \(error)")
                completion(false)
                return
            }
            
            guard let data = data else { return }
            
            // Debug: Print raw response to help troubleshooting
            if let jsonString = String(data: data, encoding: .utf8) {
                print("Server Login Response: \(jsonString)")
            }
            
            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let token = json["token"] as? String {
                    
                    // ✅ SUCCESS! Save the token to the phone.
                    self.authToken = token
                    print("✅ Logged in! Django Token: \(token)")
                    
                    DispatchQueue.main.async {
                        completion(true)
                    }
                } else {
                    print("❌ Login failed: No token found in response")
                    completion(false)
                }
            } catch {
                print("Decoding error (Login): \(error)")
                completion(false)
            }
        }.resume()
    }
    
    // MARK: - Helper: Get Auth Header
    // Automatically creates the "Authorization: Token <key>" header
    private func getAuthHeader() -> String? {
        guard let token = authToken else { return nil }
        return "Token \(token)"
    }
    
    // MARK: - Fetch Clubs
    func fetchClubs(completion: @escaping ([GolfClub]?) -> Void) {
        guard let url = URL(string: "\(baseURL)/clubs/") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        // Add the Token Header
        if let auth = getAuthHeader() {
            request.setValue(auth, forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error fetching clubs: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = data else { return }
            
            do {
                let clubs = try JSONDecoder().decode([GolfClub].self, from: data)
                DispatchQueue.main.async {
                    completion(clubs)
                }
            } catch {
                print("Decoding error (Clubs): \(error)")
                // Debug: Print data if decoding fails
                if let str = String(data: data, encoding: .utf8) {
                    print("Raw Data: \(str)")
                }
                completion(nil)
            }
        }.resume()
    }
    
    // MARK: - Create Club
        func createClub(name: String, type: String, completion: @escaping (Bool) -> Void) {
            guard let url = URL(string: "\(baseURL)/clubs/") else { return }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            // Add the Auth Token!
            if let auth = getAuthHeader() {
                request.setValue(auth, forHTTPHeaderField: "Authorization")
            }
            
            let body: [String: String] = [
                "name": name,
                "club_type": type,
            ]
            
            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: body)
            } catch {
                print("Error encoding club body: \(error)")
                completion(false)
                return
            }
            
            URLSession.shared.dataTask(with: request) { data, response, error in
                if let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 {
                    // 201 Created = Success
                    DispatchQueue.main.async {
                        completion(true)
                    }
                } else {
                    print("Failed to create club. Status: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
                    completion(false)
                }
            }.resume()
        }
    
    // MARK: - Fetch Shots
    func fetchShots(completion: @escaping ([Shot]?) -> Void) {
        guard let url = URL(string: "\(baseURL)/shots/") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        if let auth = getAuthHeader() {
            request.setValue(auth, forHTTPHeaderField: "Authorization")
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error fetching shots: \(error.localizedDescription)")
                completion(nil)
                return
            }
            
            guard let data = data else { return }
            
            do {
                let shots = try JSONDecoder().decode([Shot].self, from: data)
                DispatchQueue.main.async {
                    completion(shots)
                }
            } catch {
                print("Decoding error (Shots): \(error)")
                completion(nil)
            }
        }.resume()
    }
    
    // MARK: - Save Shot
    func saveShot(clubId: Int, distance: Double, completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: "\(baseURL)/shots/") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        if let auth = getAuthHeader() {
            request.setValue(auth, forHTTPHeaderField: "Authorization")
        }
        
        let body: [String: Any] = [
            "club": clubId,
            "distance": distance
        ]
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: body)
        } catch {
            print("Error encoding body: \(error)")
            completion(false)
            return
        }
        
        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Post error: \(error)")
                completion(false)
                return
            }
            
            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 201 {
                    DispatchQueue.main.async {
                        completion(true)
                    }
                } else {
                    print("Failed save. Status: \(httpResponse.statusCode)")
                    completion(false)
                }
            }
        }.resume()
    }
}
