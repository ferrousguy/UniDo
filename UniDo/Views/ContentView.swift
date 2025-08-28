//
//  ContentView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct ContentView: View {
  @State private var authService = AuthService()
  @State private var store = TodoStore()
  @State private var dispatcher: ActionDispatcher
  
  init() {
    let auth = AuthService()
    let store = TodoStore()
    let dispatcher = ActionDispatcher(store: store, authService: auth)
    
    self._authService = State(initialValue: auth)
    self._store = State(initialValue: store)
    self._dispatcher = State(initialValue: dispatcher)
  }
  
  var body: some View {
    Group {
      if authService.isLoggedIn {
        TodoListsView()
          .environment(store)
          .environment(dispatcher)
          .environment(authService)
      } else {
        LoginView()
          .environment(authService)
          .environment(dispatcher)
      }
    }
    .alert("Authentication Required", isPresented: .constant(dispatcher.pendingAuthAction != nil)) {
      Button("Login") {
        // Navigate to login
      }
      
      Button("Cancel", role: .cancel) {
        dispatcher.pendingAuthAction = nil
      }
    }
  }
}
