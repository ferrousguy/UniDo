//
//  LoginView.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/22/25.
//

import SwiftUI

struct LoginView: View {
  @Environment(AuthService.self) var authService
  @Environment(ActionDispatcher.self) var dispatcher
  
  @State private var email = ""
  @State private var password = ""
  
  var body: some View {
    VStack(spacing: 20) {
      Text("Login")
        .font(.largeTitle)
      
      TextField("Email", text: $email)
        .textFieldStyle(RoundedBorderTextFieldStyle())
      
      SecureField("Password", text: $password)
        .textFieldStyle(RoundedBorderTextFieldStyle())
      
      Button("Login") {
        Task {
          await authService.login(email: email, password: password)
          await dispatcher.retryPendingAction()
        }
      }
      .disabled(authService.isLoading)
    }
    .padding()
  }
}
