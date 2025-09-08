//
//  TodoState.swift
//  UniDo
//
//  Created by Joben Gohlke on 8/28/25.
//

import Foundation
import SwiftUI
import Observation

struct TodoState: Equatable {
  var lists: [TodoList] = []
  var isLoading = false
  var lastError: String?
  var pendingAction: TodoAction?
  
  var totalTodos: Int {
    lists.reduce(0) { $0 + $1.todos.count}
  }
  
  var hasSharedLists: Bool {
    lists.contains { $0.isShared }
  }
}
