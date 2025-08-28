//
//  Actions.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/23/25.
//

import Foundation
import SwiftUI

struct ActionEnvironment {
  var requireAuth: RequireAuth
  var performAsync: PerformAsync
}

struct RequireAuth {
  var isLoggedIn: () -> Bool
  var onAuthRequired: () -> Void
  
  func callAsFunction(_ action: () -> Void) {
    if isLoggedIn() {
      action()
    } else {
      onAuthRequired()
    }
  }
  
  func callAsFunction<T>(_ action: () -> T?) -> T? {
    if isLoggedIn() {
      return action()
    } else {
      onAuthRequired()
      return nil
    }
  }
}

struct PerformAsync {
  func callAsFunction(_ action: @escaping () async -> Void) {
    Task {
      await action()
    }
  }
}

private struct RequireAuthKey: EnvironmentKey {
  static let defaultValue = RequireAuth(
    isLoggedIn: { false },
    onAuthRequired: { }
  )
}

private struct PerformAsyncKey: EnvironmentKey {
  static let defaultValue = PerformAsync()
}

extension EnvironmentValues {
  var requireAuth: RequireAuth {
    get { self[RequireAuthKey.self] }
    set { self[RequireAuthKey.self] = newValue }
  }
  
  var performAsync: PerformAsync {
    get { self[PerformAsyncKey.self] }
    set { self[PerformAsyncKey.self] = newValue }
  }
}
