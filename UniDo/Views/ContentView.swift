//
//  ContentView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct ContentView: View {
  @State private var authService: AuthService
  @State private var store: TodoStore
  
  
  init() {
    let auth = AuthService()
    let store = TodoStore(middlewares: [
      AuthMiddleware(authService: auth),
      SideEffectsMiddleware(),
      LoggingMiddleware(),
      AnalyticsMiddleware()
    ])
          
    self._authService = State(initialValue: auth)
    self._store = State(initialValue: store)
  }
  
  var body: some View {
    Group {
      if authService.isLoggedIn {
        TodoListsView()
          .environment(store)
          .environment(authService)
      } else {
        LoginView()
          .environment(authService)
      }
    }
    .alert("Error", isPresented: .constant(store.state.lastError != nil)) {
      Button("OK") {
        store.dispatch(.setError(nil))
      }
    } message: {
      Text(store.state.lastError ?? "")
    }
  }
}
