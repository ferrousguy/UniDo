//
//  ContentView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct ContentView: View {
  @State private var authService = AuthService()
  @State private var todoStore = TodoStore()
  @State private var showAuthRequired = false
  
  var body: some View {
    Group {
      if authService.isLoggedIn {
        TodoListsView()
          .environment(todoStore)
          .environment(authService)
      } else {
        LoginView()
          .environment(authService)
      }
    }
    .environment(\.requireAuth, RequireAuth(
      isLoggedIn: { authService.isLoggedIn },
      onAuthRequired: { showAuthRequired = true }
    ))
    .alert("Login Required", isPresented: $showAuthRequired) {
      Button("OK") {}
    } message: {
      Text("You must be logged in to perform this action.")
    }
  }
}
