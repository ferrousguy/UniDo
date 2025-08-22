//
//  ContentView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct ContentView: View {
  @State private var authService: AuthService
  @State private var todoStore: TodoStore
  
  init() {
    let auth = AuthService()
    self._authService = State(initialValue: auth)
    self._todoStore = State(initialValue: TodoStore(authService: auth))
  }
  
  var body: some View {
    Group {
      if authService.isLoggedIn {
        TodoListsView()
          .environment(authService)
          .environment(todoStore)
      } else {
        LoginView()
          .environment(authService)
      }
    }
  }
}
