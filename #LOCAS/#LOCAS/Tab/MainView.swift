import SwiftUI

struct MainView: View {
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
                NavigationStack {
                    HouseView()
                        .navigationTitle("Home")
                }
                .tabItem {
                    Image(systemName: "house")
                }
                
                // MARK: - Search View
                NavigationStack {
                    SearchView()
                        .navigationTitle("Search")
                }
                .tabItem {
                    Image(systemName: "magnifyingglass")
                    
                    
                }
                
                // MARK: - Create View
                NavigationStack {
                    CreateView()
                        .navigationTitle("Create")
                }
                .tabItem {
                    Image(systemName: "plus")
                    
                }
                
                // MARK: - Location View
                NavigationStack {
                    LocationView()
                        .navigationTitle("Location")
                }
                .tabItem {
                    Image(systemName: "mappin")
                    
                }
                
                // MARK: - ProfileView View
                NavigationStack {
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
