import SwiftUI

struct MainView: View {
    @State var Xoffset = 2 * 70.0
    init() {
            let appearance = UITabBarAppearance()
        
            let blurEffect = UIBlurEffect(style: .systemMaterial)
            let blurEffectView = UIVisualEffectView(effect: blurEffect)
            blurEffectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            blurEffectView.frame = CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 49)
        
            appearance.backgroundImage = UIImage()
            appearance.backgroundColor = .clear
            appearance.backgroundEffect = blurEffect
            
            appearance.stackedLayoutAppearance.normal.iconColor = .gray
            
            appearance.stackedLayoutAppearance.selected.iconColor = .black
            
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    
    var body: some View {
        VStack(spacing : 10){
            TabView {
                
                // MARK: - House View
                NavigationView {
                    HouseView()
                        .navigationTitle("Home")
                }
                .tabItem {
                    Image(systemName: "house")
                }
                
                // MARK: - Search View
                NavigationView {
                    SearchView()
                        .navigationTitle("Search")
                }
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    
                    
                }
                
                // MARK: - Create View
                NavigationView {
                    CreateView()
                        .navigationTitle("Create")
                }
                .tabItem {
                    Image(systemName: "plus")
                    
                }
                
                // MARK: - Location View
                NavigationView {
                    LocationView()
                        .navigationTitle("Location")
                }
                .tabItem {
                    Image(systemName: "mappin")
                    
                }
                
                // MARK: - ProfileView View
                NavigationView {
                    ProfileView()
                        .navigationTitle("Profile")
                }
                .tabItem {
                    Image(systemName: "person.fill")
                    
                }
            }
            .padding(.bottom, -50)
        }
    }
}

#Preview {
    MainView()
}
