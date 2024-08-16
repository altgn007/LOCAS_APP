import Foundation


class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    let baseUrl = "http://localhost:3000"
    
    func login(emailOrUsername: String, password: String, completion: @escaping(Result<String, Error>) -> Void) {
        guard let url = URL(string: "\(baseUrl)/users/login") else {return}
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "emailOrUsername": emailOrUsername,
            "password": password
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: .fragmentsAllowed)
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = "Invalid response from server."
                if let httpResponse = response as? HTTPURLResponse {
                                print("HTTP Status Code: \(httpResponse.statusCode)")
                            }
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
                return
            }
            
            if let data = data {
                do {
                    let response = try JSONDecoder().decode(LoginResponse.self, from: data)
                    print("Login Response: \(response)")
                    completion(.success(response.token))
                } catch {
                    print("Failed to decode response: \(error)")
                    completion(.failure(error))
                }
            } else {
                let errorMessage = "No data received from server."
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
            }
        }

        task.resume()
    }
    
    func signup(email: String, password: String, username: String, completion: @escaping(Result<String, Error>) -> Void) {
        
        guard let url = URL(string: "\(baseUrl)/users/register") else { return }
            
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
        let body: [String: Any] = [
            "email": email,
            "password": password,
            "username": username
        ]
            
        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: .fragmentsAllowed)
            
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
                
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = "Invalid response from server."
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
                return
            }
                
            if let data = data, let responseString = String(data: data, encoding: .utf8) {
                        print("Response Data: \(responseString)")
                    }

                    if httpResponse.statusCode == 201 {
                        completion(.success("The user has been successfully created.")) // Başarılı kayıt
                    } else if httpResponse.statusCode == 409 {
                        completion(.failure(NSError(domain: "", code: 409, userInfo: [NSLocalizedDescriptionKey: "Email is already registered."]))) // E-posta zaten kayıtlı
                    } else if httpResponse.statusCode == 400 {
                        completion(.failure(NSError(domain: "", code: 400, userInfo: [NSLocalizedDescriptionKey: "Bad request. Check the input data."])))
                    } else {
                        completion(.failure(NSError(domain: "", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: "Unexpected response from server."])))
                    }
        }

        task.resume()
    }
    
    func checkUsername(username: String, completion: @escaping (Result<Bool, Error>) -> Void) {
        guard let url = URL(string: "\(baseUrl)/users/create-username") else { return }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = ["username": username]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: .fragmentsAllowed)
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                completion(.failure(error))
                return
            }
            
            guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = "Invalid response from server."
                if let httpResponse = response as? HTTPURLResponse {
                    print("HTTP Status Code: \(httpResponse.statusCode)")
                } else {
                    print("Failed to get HTTP response.")
                }
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
                return
            }
            
            print("HTTP Status Code: \(httpResponse.statusCode)")
            
            if let data = data {
                do {
                    let response = try JSONDecoder().decode(CheckUsernameResponse.self, from: data)
                    print("Response: \(response)")
                    completion(.success(response.isAvailable))
                } catch {
                    print("Failed to decode response: \(error)")
                    completion(.failure(error))
                }
            } else {
                let errorMessage = "No data received from server."
                completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
            }
        }
        
        task.resume()
    }

    
    func checkEmail(email: String, completion: @escaping (Result<Bool, Error>) -> Void) {
            guard let url = URL(string: "\(baseUrl)/users/check-email") else { return }
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            
            let body: [String: Any] = ["email": email]
            request.httpBody = try? JSONSerialization.data(withJSONObject: body, options: .fragmentsAllowed)
            
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                if let error = error {
                    completion(.failure(error))
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse, (200...299).contains(httpResponse.statusCode) else {
                    let errorMessage = "Invalid response from server."
                    completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: errorMessage])))
                    return
                }
                
                if httpResponse.statusCode == 200 || httpResponse.statusCode == 201 {
                    completion(.success(true))
                } else if httpResponse.statusCode == 409 {
                    completion(.success(false))
                } else {
                    completion(.failure(NSError(domain: "", code: -1, userInfo: [NSLocalizedDescriptionKey: "Unexpected response"])))
                }
            }
            task.resume()
        }
    
}

struct LoginResponse: Codable {
    let message: String
    let token: String
}

struct SignupResponse: Codable {
    let message: String
    let user: User
}

struct CheckUsernameResponse: Codable {
    let isAvailable: Bool
}

struct User: Codable {
    let username: String
    let email: String
    let userid: Int
}
