//
//  AuthService.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

@Observable
class AuthService {
  var currentUser: User?
  var isLoading = false
  
  var isLoggedIn: Bool { currentUser != nil }
  
  func login(email: String, password: String) async {
    isLoading = true
    // Simulate API call
    try? await Task.sleep(nanoseconds: 1_000_000_000)
    currentUser = User(email: email, name: "Test User")
    isLoading = false
  }
  
  func logout() {
    currentUser = nil
  }
}
