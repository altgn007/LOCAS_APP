import SwiftUI

/// The rule the backend enforces too (see RegisterDto): 8+ characters, a letter, a digit, a symbol.
enum PasswordRules {
    static let symbols = CharacterSet(charactersIn: "!@#%*^&$?")
    static let message = "Password must be at least 8 characters and include a letter, a number and a symbol."

    static func isValid(_ password: String) -> Bool {
        password.count >= 8
            && password.rangeOfCharacter(from: .letters) != nil
            && password.rangeOfCharacter(from: .decimalDigits) != nil
            && password.rangeOfCharacter(from: symbols) != nil
    }
}

struct PasswordCheckField: View{
    @Binding var text: String
    @FocusState var isActive
    @State var checkMinChars = false
    @State var checkLetter = false
    @State var checkPunctuation = false
    @State var checkNumber = false
    @State var showPassword = false
    var progressColor:Color{
        let containsLetters = text.rangeOfCharacter(from: .letters) != nil
        let containsNumbers = text.rangeOfCharacter(from: .decimalDigits) != nil
        let containsPunctuation = text.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#%*^&$?")) != nil
        if containsLetters && containsNumbers && containsPunctuation && text.count >= 8{
            return Color.green
        }
        else if containsLetters && !containsNumbers && !containsPunctuation{
            return Color.red
        }
        else if !containsLetters && containsNumbers && !containsPunctuation{
            return Color.red
        }
        else if containsLetters && containsNumbers && !containsPunctuation{
            return Color.red
        }
        else if containsLetters && containsNumbers && containsPunctuation{
            return Color.blue
        }
        else {
            return .gray
        }
    }
    var body: some View{
        VStack(alignment: .leading, spacing: 24){
            ZStack(alignment:.leading){
                ZStack{
                    SecureField("",text: $text)
                        .padding(.leading)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55).focused($isActive)
                        .background(.gray.opacity(0.3),in:.rect(cornerRadius: 1))
                        .opacity(showPassword ? 0 : 1)
                    
                    TextField("", text: $text)
                        .padding(.leading)
                        .frame(maxWidth: .infinity)
                        .frame(height: 55).focused($isActive)
                        .background(.gray.opacity(0.3),in: .rect(cornerRadius: 1))
                        .opacity(showPassword ? 1 : 0)
                }
                Text("Password").padding(.horizontal)
                    .offset(y: (isActive || !text.isEmpty) ? -50 : 0)
                    .animation(.spring, value: isActive)
                    .foregroundStyle(isActive ? .primary : .secondary)
                    .onTapGesture {
                        isActive = true
                    }
                    .onChange(of: text, { oldValue, newValue in withAnimation{
                        checkMinChars = newValue .count >= 8
                        checkLetter = newValue.rangeOfCharacter(from: .letters) != nil
                        checkNumber = newValue.rangeOfCharacter(from: .decimalDigits) != nil
                        checkPunctuation = newValue.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#%*^&$?")) != nil
                    }
                    })
            }
            .overlay(alignment: .trailing){
                Image(systemName: showPassword ? "eye.fill" : "eye.slash.fill")
                    .padding(16)
                    .contentShape(Rectangle())
                    .foregroundStyle(showPassword ? .primary : .secondary)
                    .onTapGesture {
                        showPassword.toggle()
                    }
            }
            VStack(alignment: .leading, spacing: 10){
                CheckText(text: "Minimum 8 characters", check: $checkMinChars)
                CheckText(text: "At least one letter", check: $checkLetter)
                CheckText(text: "(!@#$%*^&?)", check: $checkPunctuation)
                CheckText(text: "At least one number", check: $checkNumber)
            }
        }
    }
}


struct CheckText: View {
    let text : String
    @Binding var check: Bool
    var body: some View{
        HStack{
            Image(systemName: check ? "checkmark.circle.fill" : "circle")
                .contentTransition(.symbolEffect)
            Text(text)
        }
        .foregroundColor(check ? .primary : .secondary)
    }
}
