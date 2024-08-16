//
//  AppState.swift
//  #LOCAS
//
//  Created by Mehmet Ali Atagun on 13.08.2024.
//

import Foundation


class AppState: ObservableObject {
    
    @Published var isSignedIn: Bool = false
    @Published var isChecked: Bool = false

}
